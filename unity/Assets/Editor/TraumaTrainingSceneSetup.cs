#if UNITY_EDITOR
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;
using System.IO;

public static class TraumaTrainingSceneSetup
{
    [MenuItem("Game/Создать стартовую сцену учебного центра")]
    public static void CreateScene()
    {
        var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
        var root = new GameObject("Trauma Training Game");
        root.AddComponent<TraumaTrainingGame>();
        Directory.CreateDirectory("Assets/Scenes");
        EditorSceneManager.SaveScene(scene, "Assets/Scenes/Training.unity");
        EditorBuildSettings.scenes = new[] { new EditorBuildSettingsScene("Assets/Scenes/Training.unity", true) };
        Debug.Log("Сцена создана. Нажмите Play для запуска.");
    }
}
#endif
