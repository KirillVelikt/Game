using UnityEngine;
using UnityEngine.UI;
using UnityEngine.EventSystems;
using System.Collections.Generic;

// Unity 2022.3 LTS+. Add this component to an empty GameObject in a scene.
// It builds a complete, lightweight first-person training level at runtime.
public class TraumaTrainingGame : MonoBehaviour
{
    CharacterController controller;
    Camera cam;
    Text statusText, objectiveText, promptText;
    float yaw, pitch, speed = 4.5f;
    bool started, completed;
    int step;
    readonly string[] objectives = {
        "Осмотрите учебный манекен и подойдите к нему.",
        "Найдите диагностический планшет и нажмите E.",
        "Подойдите к учебной рентген-панели и нажмите E.",
        "Задание завершено. Вы прошли учебный сценарий."
    };

    void Start() { BuildLevel(); }

    void BuildLevel()
    {
        RenderSettings.ambientLight = new Color(.58f, .62f, .68f);
        RenderSettings.fog = true; RenderSettings.fogColor = new Color(.72f,.77f,.82f); RenderSettings.fogDensity = .012f;
        MakeRoom();
        var player = new GameObject("Player");
        player.transform.position = new Vector3(0, 1, -6);
        controller = player.AddComponent<CharacterController>();
        controller.height = 1.8f; controller.radius = .32f; controller.center = new Vector3(0,.9f,0);
        var cameraGO = new GameObject("First Person Camera");
        cameraGO.transform.SetParent(player.transform); cameraGO.transform.localPosition = new Vector3(0,1.55f,0);
        cam = cameraGO.AddComponent<Camera>(); cam.fieldOfView = 76;
        cameraGO.AddComponent<AudioListener>();
        yaw = 0; pitch = 0;
        MakeTarget("Учебный манекен", new Vector3(-2, .75f, 1), new Color(.78f,.68f,.55f), 1.25f);
        MakeTarget("Диагностический планшет", new Vector3(2, 1.1f, 1), new Color(.15f,.7f,.85f), .45f);
        MakeTarget("Рентген-панель", new Vector3(0, 1.7f, 5), new Color(.12f,.2f,.27f), 1.8f);
        MakeLabel("УЧЕБНЫЙ ЦЕНТР", new Vector3(0,3.3f,5.7f), 2.4f);
        BuildUI();
        Cursor.lockState = CursorLockMode.Locked; Cursor.visible = false;
        started = true; UpdateObjective();
    }

    void MakeRoom()
    {
        MakeCube("Floor", new Vector3(0,-.15f,0), new Vector3(14,.3f,18), new Color(.78f,.81f,.83f));
        MakeCube("Back wall", new Vector3(0,2,9), new Vector3(14,4,.3f), new Color(.86f,.88f,.9f));
        MakeCube("Left wall", new Vector3(-7,2,0), new Vector3(.3f,4,18), new Color(.86f,.88f,.9f));
        MakeCube("Right wall", new Vector3(7,2,0), new Vector3(.3f,4,18), new Color(.86f,.88f,.9f));
        MakeCube("Ceiling", new Vector3(0,4.1f,0), new Vector3(14,.2f,18), new Color(.92f,.93f,.95f));
        for(int i=-1;i<=1;i++) {
            MakeCube("Ceiling light", new Vector3(i*4,3.95f,0), new Vector3(1.7f,.06f,5), Color.white);
            var lightGO = new GameObject("Soft ceiling light"); lightGO.transform.position = new Vector3(i*4,3.6f,0);
            var l=lightGO.AddComponent<Light>(); l.type=LightType.Point; l.range=9; l.intensity=2.2f; l.color=new Color(.83f,.9f,1f);
        }
        MakeCube("Reception desk", new Vector3(0,.55f,-1), new Vector3(4,1.1f,.8f), new Color(.25f,.36f,.45f));
        MakeCube("Desk top", new Vector3(0,1.13f,-1), new Vector3(4.2f,.12f,1), new Color(.15f,.22f,.3f));
    }

    void MakeCube(string n, Vector3 p, Vector3 s, Color c) {
        var g=GameObject.CreatePrimitive(PrimitiveType.Cube); g.name=n; g.transform.position=p; g.transform.localScale=s;
        var m=new Material(Shader.Find("Standard")); m.color=c; g.GetComponent<Renderer>().material=m;
    }

    void MakeTarget(string n, Vector3 p, Color c, float scale) {
        var g=GameObject.CreatePrimitive(n=="Учебный манекен"?PrimitiveType.Capsule:PrimitiveType.Cube);
        g.name=n; g.transform.position=p; g.transform.localScale=n=="Учебный манекен"?new Vector3(.65f,1.5f,.45f):new Vector3(scale,scale,scale);
        var m=new Material(Shader.Find("Standard")); m.color=c; g.GetComponent<Renderer>().material=m;
        g.AddComponent<TrainingInteractable>().label=n;
        if(n=="Рентген-панель") { g.transform.localScale=new Vector3(2.4f,1.8f,.16f); }
    }

    void MakeLabel(string value, Vector3 pos, float size) {
        var go=new GameObject("Room sign"); go.transform.position=pos;
        var t=go.AddComponent<TextMesh>(); t.text=value; t.fontSize=72; t.characterSize=.045f; t.anchor=TextAnchor.MiddleCenter; t.color=new Color(.1f,.22f,.32f);
    }

    void BuildUI()
    {
        var canvasGO=new GameObject("HUD"); var canvas=canvasGO.AddComponent<Canvas>(); canvas.renderMode=RenderMode.ScreenSpaceOverlay;
        canvasGO.AddComponent<CanvasScaler>().uiScaleMode=CanvasScaler.ScaleMode.ScaleWithScreenSize;
        canvasGO.AddComponent<GraphicRaycaster>();
        objectiveText=MakeText(canvas.transform,"Objective",new Vector2(0,1),new Vector2(.5f,1),new Vector2(0,-28),26,TextAnchor.UpperCenter);
        statusText=MakeText(canvas.transform,"Status",new Vector2(0,1),new Vector2(.5f,1),new Vector2(0,-75),18,TextAnchor.UpperCenter);
        promptText=MakeText(canvas.transform,"Prompt",new Vector2(.5f,.5f),new Vector2(.5f,.5f),new Vector2(0,-52),20,TextAnchor.MiddleCenter);
        promptText.text="+";
        MakeText(canvas.transform,"Controls",new Vector2(0,0),new Vector2(0,0),new Vector2(18,18),16,TextAnchor.LowerLeft).text="WASD — движение   •   мышь — обзор   •   E — взаимодействие   •   Esc — курсор";
    }

    Text MakeText(Transform parent,string n,Vector2 anchor,Vector2 pivot,Vector2 pos,int size,TextAnchor align) {
        var go=new GameObject(n); go.transform.SetParent(parent,false); var r=go.AddComponent<RectTransform>();
        r.anchorMin=r.anchorMax=anchor; r.pivot=pivot; r.anchoredPosition=pos; r.sizeDelta=new Vector2(1100,50);
        var t=go.AddComponent<Text>(); t.font=Resources.GetBuiltinResource<Font>("Arial.ttf"); t.fontSize=size; t.alignment=align; t.color=Color.white;
        t.horizontalOverflow=HorizontalWrapMode.Wrap; t.verticalOverflow=VerticalWrapMode.Overflow;
        var sh=go.AddComponent<Shadow>(); sh.effectColor=Color.black; sh.effectDistance=new Vector2(1,-1); return t;
    }

    void Update()
    {
        if(!started) return;
        if(Input.GetKeyDown(KeyCode.Escape)) { Cursor.lockState=CursorLockMode.None; Cursor.visible=true; }
        if(Cursor.lockState==CursorLockMode.Locked) {
            yaw += Input.GetAxis("Mouse X")*2.2f; pitch -= Input.GetAxis("Mouse Y")*2.2f; pitch=Mathf.Clamp(pitch,-80,80);
            transformPlayerRotation();
            float x=Input.GetAxis("Horizontal"), z=Input.GetAxis("Vertical");
            Vector3 move=transform.forward*z+transform.right*x; move=Vector3.ClampMagnitude(move,1)*speed;
            if(!controller.isGrounded) move.y=-9.81f; else move.y=-1f;
            controller.Move(move*Time.deltaTime);
            if(Input.GetKeyDown(KeyCode.E)) Interact();
        }
        var hit=Physics.Raycast(cam.transform.position,cam.transform.forward,out RaycastHit rh,3f);
        promptText.text=hit && rh.collider.GetComponent<TrainingInteractable>() ? "[ E ]  " + rh.collider.GetComponent<TrainingInteractable>().label : "+";
    }

    void transformPlayerRotation() { transform.rotation=Quaternion.Euler(0,yaw,0); cam.transform.localRotation=Quaternion.Euler(pitch,0,0); }

    void Interact()
    {
        if(Physics.Raycast(cam.transform.position,cam.transform.forward,out RaycastHit hit,3f)) {
            var target=hit.collider.GetComponent<TrainingInteractable>();
            if(target==null) return;
            if(step==0 && target.label=="Учебный манекен") step=1;
            else if(step==1 && target.label=="Диагностический планшет") step=2;
            else if(step==2 && target.label=="Рентген-панель") step=3;
            else { statusText.text="Сначала выполните текущий пункт задания."; return; }
            UpdateObjective();
        }
    }

    void UpdateObjective() {
        objectiveText.text=objectives[Mathf.Clamp(step,0,objectives.Length-1)];
        statusText.text=step>=3?"Сценарий пройден • Нажмите Esc, чтобы освободить курсор":"Учебный сценарий • Этап "+(step+1)+"/3";
        if(step>=3) completed=true;
    }
}

public class TrainingInteractable : MonoBehaviour { public string label; }
