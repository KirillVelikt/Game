using UnityEngine;
using UnityEngine.UI;

public class GameBootstrap : MonoBehaviour
{
    private CharacterController player;
    private float yaw, pitch;
    private Text hint;
    private Vector2 touchStart;
    private bool dragging;

    void Start()
    {
        Application.targetFrameRate = 60;
        BuildRoom();
        BuildPlayer();
        BuildHud();
    }

    void BuildRoom()
    {
        RenderSettings.ambientLight = new Color(.55f, .62f, .72f);
        RenderSettings.fog = true;
        RenderSettings.fogColor = new Color(.68f, .75f, .82f);
        RenderSettings.fogDensity = .012f;
        CreateCube("Floor", new Vector3(0,-.15f,0), new Vector3(18,.3f,18), new Color(.72f,.76f,.79f));
        CreateCube("Back wall", new Vector3(0,2,8.8f), new Vector3(18,4,.3f), new Color(.82f,.86f,.89f));
        CreateCube("Left wall", new Vector3(-8.8f,2,0), new Vector3(.3f,4,18), new Color(.82f,.86f,.89f));
        CreateCube("Right wall", new Vector3(8.8f,2,0), new Vector3(.3f,4,18), new Color(.82f,.86f,.89f));
        CreateCube("Examination table", new Vector3(0,.95f,1.8f), new Vector3(2.6f,.22f,4.2f), new Color(.13f,.42f,.58f));
        CreateCube("Cabinet", new Vector3(-4,1.2f,3.8f), new Vector3(1.3f,2.4f,.7f), new Color(.87f,.9f,.92f));
        CreateCube("Monitor", new Vector3(2.5f,1.9f,3.8f), new Vector3(1.5f,1f,.12f), new Color(.04f,.16f,.22f));
        CreateCube("Light panel", new Vector3(0,3.85f,0), new Vector3(4,.08f,2), new Color(.94f,.98f,1f));
        var light = new GameObject("Room light").AddComponent<Light>();
        light.type = LightType.Directional; light.intensity = 1.15f; light.transform.rotation = Quaternion.Euler(50,-25,0);
    }

    void CreateCube(string name, Vector3 pos, Vector3 scale, Color color)
    {
        var go = GameObject.CreatePrimitive(PrimitiveType.Cube);
        go.name = name; go.transform.position = pos; go.transform.localScale = scale;
        var mat = new Material(Shader.Find("Standard")); mat.color = color;
        go.GetComponent<Renderer>().material = mat;
    }

    void BuildPlayer()
    {
        var go = new GameObject("First Person Player");
        go.transform.position = new Vector3(0,1.1f,-5.5f);
        player = go.AddComponent<CharacterController>();
        player.height = 1.7f; player.radius = .32f;
        var cam = new GameObject("Player Camera").AddComponent<Camera>();
        cam.transform.SetParent(go.transform); cam.transform.localPosition = new Vector3(0,.55f,0);
        cam.fieldOfView = 76;
        go.AddComponent<AudioListener>();
    }

    void BuildHud()
    {
        var canvasGo = new GameObject("HUD");
        var canvas = canvasGo.AddComponent<Canvas>(); canvas.renderMode = RenderMode.ScreenSpaceOverlay;
        canvasGo.AddComponent<CanvasScaler>().uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
        canvasGo.AddComponent<GraphicRaycaster>();
        var labelGo = new GameObject("Instruction");
        labelGo.transform.SetParent(canvas.transform,false);
        var rect = labelGo.AddComponent<RectTransform>();
        rect.anchorMin = new Vector2(.05f,.82f); rect.anchorMax = new Vector2(.95f,.98f);
        rect.offsetMin = Vector2.zero; rect.offsetMax = Vector2.zero;
        hint = labelGo.AddComponent<Text>();
        hint.font = Resources.GetBuiltinResource<Font>("Arial.ttf");
        hint.fontSize = 25; hint.color = Color.white; hint.alignment = TextAnchor.UpperLeft;
        hint.text = "TRAUMA SIMULATOR  |  Учебный режим\nWASD / левый стик — движение • мышь / свайп — обзор";
    }

    void Update()
    {
        if (player == null) return;
        float x = Input.GetAxis("Horizontal"), z = Input.GetAxis("Vertical");
        Vector3 move = player.transform.right*x + player.transform.forward*z;
        player.SimpleMove(move * 3.8f);
        if (Input.GetMouseButton(0))
        {
            yaw += Input.GetAxis("Mouse X") * 2.2f;
            pitch -= Input.GetAxis("Mouse Y") * 2.2f;
            pitch = Mathf.Clamp(pitch,-78,78);
            player.transform.rotation = Quaternion.Euler(0,yaw,0);
            Camera.main.transform.localRotation = Quaternion.Euler(pitch,0,0);
        }
    }
}
