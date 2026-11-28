#if UNITY_EDITOR
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;
using System.IO;

[InitializeOnLoad]
public static class BootstrapScene
{
    static BootstrapScene()
    {
        EditorApplication.delayCall += EnsureScene;
    }

    static void EnsureScene()
    {
        const string folder = "Assets/Scenes";
        const string path = folder + "/Main.unity";
        if (File.Exists(path)) return;
        if (!AssetDatabase.IsValidFolder(folder))
            AssetDatabase.CreateFolder("Assets", "Scenes");
        var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
        var root = new GameObject("Game Bootstrap");
        root.AddComponent<GameBootstrap>();
        EditorSceneManager.SaveScene(scene, path);
        AssetDatabase.Refresh();
    }
}
#endif
