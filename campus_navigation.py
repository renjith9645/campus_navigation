import cv2
import numpy as np
import RPi.GPIO as GPIO
import time
import math
import heapq
from flask import *
import threading
from ultralytics import YOLO
from picamera2 import Picamera2

picam = Picamera2()
picam.preview_configuration.main.size = (480, 480)
picam.preview_configuration.main.format = "RGB888"
picam.preview_configuration.main.align()
picam.configure("preview")
picam.start()

model = YOLO("yolov8n.pt")
threshold = 0.5
detected_person = "NO PERSON"
map_frame = None
app = Flask(__name__)
command = None

GPIO.setmode(GPIO.BCM)
GPIO.setwarnings(False)

IN1=17
IN2=27
IN3=22
IN4=23

TRIG=5
ECHO=6

BUZZER = 18

man_flag=0
aut_flag=0

GPIO.setup(IN1,GPIO.OUT)
GPIO.setup(IN2,GPIO.OUT)
GPIO.setup(IN3,GPIO.OUT)
GPIO.setup(IN4,GPIO.OUT)

GPIO.setup(TRIG,GPIO.OUT)
GPIO.setup(ECHO,GPIO.IN)

GPIO.setup(BUZZER, GPIO.OUT)

def forward():
    GPIO.output(IN1,1)
    GPIO.output(IN2,0)
    GPIO.output(IN3,1)
    GPIO.output(IN4,0)

def stop():
    GPIO.output(IN1,0)
    GPIO.output(IN2,0)
    GPIO.output(IN3,0)
    GPIO.output(IN4,0)

def backward():
    GPIO.output(IN1,0)
    GPIO.output(IN2,1)
    GPIO.output(IN3,0)
    GPIO.output(IN4,1)

def turn_left():
    GPIO.output(IN1,0)
    GPIO.output(IN2,1)
    GPIO.output(IN3,1)
    GPIO.output(IN4,0)
    time.sleep(0.7)
    stop()

def turn_right():
    GPIO.output(IN1,1)
    GPIO.output(IN2,0)
    GPIO.output(IN3,0)
    GPIO.output(IN4,1)
    time.sleep(0.7)
    stop()

def buzzer_alert():
    for _ in range(3):
        GPIO.output(BUZZER, 1)
        time.sleep(0.2)
        GPIO.output(BUZZER, 0)
        time.sleep(0.2)

def get_distance():

    GPIO.output(TRIG,False)
    time.sleep(0.05)

    GPIO.output(TRIG,True)
    time.sleep(0.00001)
    GPIO.output(TRIG,False)

    start=time.time()
    end=time.time()

    while GPIO.input(ECHO)==0:
        start=time.time()

    while GPIO.input(ECHO)==1:
        end=time.time()

    duration=end-start
    distance=duration*17150

    return distance

GRID_SIZE=30
grid=np.zeros((GRID_SIZE,GRID_SIZE))

robot_x=0
robot_y=0

goal=None

direction="SOUTH"

def heuristic(a,b):
    return abs(a[0]-b[0])+abs(a[1]-b[1])

def astar(grid,start,goal):

    neighbors=[(1,0),(-1,0),(0,1),(0,-1)]

    close=set()
    came_from={}

    gscore={start:0}
    fscore={start:heuristic(start,goal)}

    open_list=[]
    heapq.heappush(open_list,(fscore[start],start))

    while open_list:

        current=heapq.heappop(open_list)[1]

        if current==goal:

            path=[]
            while current in came_from:
                path.append(current)
                current=came_from[current]

            return path[::-1]

        close.add(current)

        for i,j in neighbors:

            neighbor=(current[0]+i,current[1]+j)

            if not (0<=neighbor[0]<GRID_SIZE and 0<=neighbor[1]<GRID_SIZE):
                continue

            #DISABLED OBSTACLE AVOIDANCE
            if grid[neighbor]==1:
                continue

            tentative_g=gscore[current]+1

            if neighbor in close and tentative_g>=gscore.get(neighbor,0):
                continue

            if tentative_g<gscore.get(neighbor,9999):

                came_from[neighbor]=current
                gscore[neighbor]=tentative_g
                fscore[neighbor]=tentative_g+heuristic(neighbor,goal)

                heapq.heappush(open_list,(fscore[neighbor],neighbor))

    return []

def draw_map(path):
    global map_frame

    img=np.zeros((GRID_SIZE,GRID_SIZE,3),dtype=np.uint8)

    for x in range(GRID_SIZE):
        for y in range(GRID_SIZE):
            if grid[x][y]==1:
                img[y][x]=(0,0,255)

    for p in path:
        img[p[1]][p[0]]=(0,255,0)

    img[robot_y][robot_x]=(255,0,0)

    if goal:
        img[goal[1]][goal[0]]=(0,255,255)

    img=cv2.resize(img,(500,500),interpolation=cv2.INTER_NEAREST)
    cv2.imshow("Robot Map",img)
    map_frame = img.copy()
    

def update_obstacle():

    global grid

    if direction=="EAST" and robot_x+1<GRID_SIZE:
        grid[robot_x+1][robot_y]=1

    elif direction=="WEST" and robot_x-1>=0:
        grid[robot_x-1][robot_y]=1

    elif direction=="NORTH" and robot_y-1>=0:
        grid[robot_x][robot_y-1]=1

    elif direction=="SOUTH" and robot_y+1<GRID_SIZE:
        grid[robot_x][robot_y+1]=1

def rotate_to(target):

    global direction

    dirs=["NORTH","EAST","SOUTH","WEST"]

    current_index=dirs.index(direction)
    target_index=dirs.index(target)

    diff=(target_index-current_index)%4

    if diff==1:
        turn_right()
    elif diff==2:
        turn_right()
        turn_right()
    elif diff==3:
        turn_left()

    direction=target

def move_forward():
    forward()
    time.sleep(0.4)
    stop()

def move_to(next_node):

    global robot_x,robot_y

    dx=next_node[0]-robot_x
    dy=next_node[1]-robot_y

    if dx==1:
        target="EAST"
    elif dx==-1:
        target="WEST"
    elif dy==1:
        target="SOUTH"
    elif dy==-1:
        target="NORTH"

    rotate_to(target)
    move_forward()

    robot_x+=dx
    robot_y+=dy

@app.route('/api/command', methods=['POST'])
def receive_command():
    global goal,aut_flag

    data = request.json
    cmd = data.get("command")

    if cmd is None:
        return jsonify({"status":"error","message":"No command"}),400

    cmd = cmd.upper()

    if cmd == "A" and aut_flag==1:
        goal = (10,20)
    elif cmd == "B" and aut_flag==1:
        goal = (20,5)
    elif cmd == "C" and aut_flag==1:
        goal = (5,25)
    elif cmd == "D" and aut_flag==1:
        goal = (15,15)
    elif cmd == "E" and aut_flag==1:
        goal = (0,0)
    else:
        return jsonify({"status":"error","message":"Invalid command"}),400

    print("Received Command:",cmd," Goal:",goal)

    return jsonify({
        "status":"success",
        "command":cmd,
        "goal":goal
    })

@app.route('/control', methods=['POST'])
def control():
    global man_flag
    try:
        data = request.get_json()
        rec_data = data.get('command', '')
        print(rec_data)
        
        if rec_data == 'A' and man_flag==1:
            forward()
        elif rec_data == 'B' and man_flag==1:
            backward()
        elif rec_data == 'C' and man_flag==1:
            turn_left()
        elif rec_data == 'D' and man_flag==1:
            turn_right()
        elif rec_data == 'E' and man_flag==1:
            stop()

        return jsonify({'status': 'success', 'command': rec_data}), 200
    except Exception as e:
        print(e)
        return jsonify({'status': 'error', 'message': str(e)}), 500

@app.route('/automatic', methods=['POST'])
def automatic():
    global man_flag,aut_flag
    try:
        data_aut_check = request.get_json()
        data_aut = data_aut_check.get('command', '')
        print(data_aut)
        if data_aut == 'A':
            man_flag=1
            aut_flag=0
        elif data_aut == 'B':
            man_flag=0
            aut_flag=1
        return jsonify({'status': 'success', 'command': data_aut}), 200
    except Exception as e:
        print(e)
        return jsonify({'status': 'error', 'message': str(e)}), 500

def robot_loop():

    global goal

    while True:

        if goal is None:
            time.sleep(0.5)
            continue

        distance=get_distance()
        print(distance)

        if distance<25:

            stop()
            update_obstacle()
            time.sleep(15)
            buzzer_alert()

        path=astar(grid,(robot_x,robot_y),goal)

        draw_map(path)

        if len(path)>0:

            next_node=path[0]
            move_to(next_node)

        if (robot_x,robot_y)==goal:

            print("Goal reached")
            goal=None
            stop()

        if cv2.waitKey(1)==27:
            break

@app.route("/")
def index():
    return render_template_string(HTML_PAGE)

# ---------------- HTML ----------------


HTML_PAGE = """
<!DOCTYPE html>
<html>

<head>

<meta name="viewport" content="width=device-width, initial-scale=1">

<title>Smart Robot Dashboard</title>

<style>

body{
    margin:0;
    padding:0;
    background:#f2f2f2;
    font-family:Arial,sans-serif;
    text-align:center;
}

.header{
    background:#2196F3;
    color:white;
    padding:15px;
    font-size:28px;
    font-weight:bold;
}

.card{
    background:white;
    margin:15px;
    padding:15px;
    border-radius:10px;
    box-shadow:0 2px 10px rgba(0,0,0,0.2);
}

img{
    width:100%;
    max-width:700px;
    border-radius:10px;
}

button{
    width:120px;
    height:55px;
    margin:5px;
    border:none;
    border-radius:8px;
    color:white;
    font-size:18px;
    cursor:pointer;
}

.forward{
    background:#4CAF50;
}

.back{
    background:#f44336;
}

.left{
    background:#ff9800;
}

.right{
    background:#ff9800;
}

.stop{
    background:black;
}

.manual{
    background:#009688;
}

.auto{
    background:#673AB7;
}

.goal{
    background:#2196F3;
}

.distance{
    font-size:24px;
    font-weight:bold;
}

.person_detected{
    color:green;
    font-size:35px;
    font-weight:bold;
}

.no_person{
    color:red;
    font-size:35px;
    font-weight:bold;
}

</style>

</head>

<body>

<div class="header">
SMART ROBOT CONTROL PANEL
</div>

<div class="card">

<h2>Live Camera Feed</h2>

<img src="/video_feed">

</div>

<div class="card">

<h2>Road Map Navigation</h2>

<img src="/map_feed">

</div>

<div class="card">

<h2>Person Detection Status</h2>

<div id="person_status" class="no_person">
NO PERSON
</div>

</div>

<div class="card">

<div class="distance">
Distance :
<span id="distance">--</span> cm
</div>

</div>

<div class="card">

<h2>Mode Selection</h2>

<button class="manual"
onclick="setMode('A')">
MANUAL
</button>

<button class="auto"
onclick="setMode('B')">
AUTO
</button>

</div>

<div class="card">

<h2>Manual Control</h2>

<button class="forward"
onclick="sendControl('A')">
FORWARD
</button>

<br><br>

<button class="left"
onclick="sendControl('C')">
LEFT
</button>

<button class="right"
onclick="sendControl('D')">
RIGHT
</button>

<br><br>

<button class="back"
onclick="sendControl('B')">
BACK
</button>

<br><br>

<button class="stop"
onclick="sendControl('E')">
STOP
</button>

</div>

<div class="card">

<h2>Auto Navigation Goals</h2>

<button class="goal"
onclick="sendGoal('A')">
A
</button>

<button class="goal"
onclick="sendGoal('B')">
B
</button>

<button class="goal"
onclick="sendGoal('C')">
C
</button>

<button class="goal"
onclick="sendGoal('D')">
D
</button>

<button class="goal"
onclick="sendGoal('E')">
E
</button>

</div>

<script>

function setMode(cmd){

fetch('/automatic',{
method:'POST',
headers:{
'Content-Type':'application/json'
},
body:JSON.stringify({
command:cmd
})
})
.then(response=>response.json())
.then(data=>{
console.log(data);
});

}

function sendControl(cmd){

fetch('/control',{
method:'POST',
headers:{
'Content-Type':'application/json'
},
body:JSON.stringify({
command:cmd
})
})
.then(response=>response.json())
.then(data=>{
console.log(data);
});

}

function sendGoal(cmd){

fetch('/api/command',{
method:'POST',
headers:{
'Content-Type':'application/json'
},
body:JSON.stringify({
command:cmd
})
})
.then(response=>response.json())
.then(data=>{
console.log(data);
});

}

function updateDistance(){

fetch('/distance')
.then(response=>response.text())
.then(data=>{
document.getElementById('distance').innerHTML=data;
});

}

function updatePerson(){

fetch('/person_status')
.then(response=>response.text())
.then(data=>{

let obj=document.getElementById('person_status');

obj.innerHTML=data;

if(data=="PERSON DETECTED"){

obj.className="person_detected";

}
else{

obj.className="no_person";

}

});

}

setInterval(updateDistance,500);
setInterval(updatePerson,500);

</script>

</body>

</html>

"""

def generate_frames():

    global detected_person

    last_detect = 0

    while True:

        frame = picam.capture_array()

        results = model(frame)[0]

        person_found = False

        for result in results.boxes.data.tolist():

            x1, y1, x2, y2, score, class_id = result

            if score < threshold:
                continue

            label = results.names[int(class_id)]

            if label.lower() == "person":

                person_found = True

                cv2.rectangle(
                    frame,
                    (int(x1), int(y1)),
                    (int(x2), int(y2)),
                    (0,255,0),
                    2
                )

                cv2.putText(
                    frame,
                    "PERSON",
                    (int(x1), int(y1)-10),
                    cv2.FONT_HERSHEY_SIMPLEX,
                    0.8,
                    (0,255,0),
                    2
                )

                if time.time() - last_detect > 10:

                    print("PERSON DETECTED")

                    last_detect = time.time()

        if person_found:
            detected_person = "PERSON DETECTED"
        else:
            detected_person = "NO PERSON"

        ret, buffer = cv2.imencode('.jpg', frame)

        frame_bytes = buffer.tobytes()

        yield (
            b'--frame\r\n'
            b'Content-Type: image/jpeg\r\n\r\n'
            + frame_bytes +
            b'\r\n'
        )
def generate_map():

    global map_frame

    while True:

        if map_frame is None:
            blank = np.zeros((500,500,3),dtype=np.uint8)
            ret, buffer = cv2.imencode('.jpg', blank)
        else:
            ret, buffer = cv2.imencode('.jpg', map_frame)

        yield (
            b'--frame\r\n'
            b'Content-Type: image/jpeg\r\n\r\n'
            + buffer.tobytes() +
            b'\r\n'
        )

        time.sleep(0.1)
@app.route("/map_feed")
def map_feed():
    return Response(
        generate_map(),
        mimetype='multipart/x-mixed-replace; boundary=frame'
    )
@app.route("/person_status")
def person_status():
    global detected_person
    return detected_person
@app.route("/distance")
def distance():
    return str(round(get_distance(),2))
@app.route("/video_feed")
def video_feed():

    return Response(
        generate_frames(),
        mimetype='multipart/x-mixed-replace; boundary=frame'
    )

threading.Thread(target=robot_loop).start()

app.run(host='0.0.0.0',port=5000)
