#if UNITY_EDITOR
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;
using System.IO;

public static class CairoPrototypeBootstrap
{
    [MenuItem("Cairo Shadows/Create Prototype Scene")]
    public static void CreateScene()
    {
        const string folder = "Assets/Scenes";
        if (!AssetDatabase.IsValidFolder(folder))
        {
            if (!AssetDatabase.IsValidFolder("Assets")) AssetDatabase.CreateFolder("Assets", "Scenes");
            else AssetDatabase.CreateFolder("Assets", "Scenes");
        }

        Scene scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
        RenderSettings.ambientLight = new Color(.48f, .50f, .55f);
        GameObject sun = new GameObject("Sun");
        Light light = sun.AddComponent<Light>();
        light.type = LightType.Directional;
        light.intensity = 1.25f;
        sun.transform.rotation = Quaternion.Euler(48, -28, 0);

        MakeBlock("City Ground", new Vector3(0, -.55f, 0), new Vector3(100, 1, 100), new Color(.22f,.24f,.26f));
        MakeBlock("Main Road", new Vector3(0, .02f, 0), new Vector3(12, .08f, 100), new Color(.07f,.075f,.085f));
        MakeBlock("Cross Road", new Vector3(0, .03f, 0), new Vector3(100, .08f, 10), new Color(.07f,.075f,.085f));
        for (int x = -4; x <= 4; x++)
        for (int z = -4; z <= 4; z++)
        {
            if (Mathf.Abs(x) <= 1 || Mathf.Abs(z) <= 1) continue;
            float height = 5 + ((x * 13 + z * 7) % 5 + 5) % 5 * 2;
            MakeBlock("Cairo Block " + x + "_" + z,
                new Vector3(x * 10, height * .5f, z * 10),
                new Vector3(7, height, 7),
                new Color(.48f,.43f,.36f));
        }

        GameObject player = GameObject.CreatePrimitive(PrimitiveType.Capsule);
        player.name = "Prototype Player";
        player.transform.position = new Vector3(0, 1.2f, -12);
        Object.DestroyImmediate(player.GetComponent<CapsuleCollider>());
        player.AddComponent<CharacterController>();
        player.AddComponent<CairoPrototypePlayer>();

        GameObject cameraObject = new GameObject("Third Person Camera");
        Camera camera = cameraObject.AddComponent<Camera>();
        camera.fieldOfView = 65;
        cameraObject.tag = "MainCamera";
        var follow = cameraObject.AddComponent<CairoPrototypeCamera>();
        follow.target = player.transform;
        cameraObject.transform.position = player.transform.position + new Vector3(0, 4, -6);

        for (int i = 0; i < 5; i++)
        {
            GameObject target = GameObject.CreatePrimitive(PrimitiveType.Capsule);
            target.name = "Training Target " + (i + 1);
            target.transform.position = new Vector3(-8 + i * 4, 1, 12 + (i % 2) * 5);
            target.GetComponent<Renderer>().sharedMaterial = MakeMaterial(new Color(.55f,.12f,.1f));
        }

        string scenePath = folder + "/CairoPrototype.unity";
        EditorSceneManager.SaveScene(scene, scenePath);
        EditorBuildSettings.scenes = new[] { new EditorBuildSettingsScene(scenePath, true) };
        AssetDatabase.SaveAssets();
        Debug.Log("Cairo Shadows prototype scene created. Press Play to test.");
    }

    static void MakeBlock(string name, Vector3 position, Vector3 scale, Color color)
    {
        GameObject block = GameObject.CreatePrimitive(PrimitiveType.Cube);
        block.name = name;
        block.transform.position = position;
        block.transform.localScale = scale;
        block.GetComponent<Renderer>().sharedMaterial = MakeMaterial(color);
    }

    static Material MakeMaterial(Color color)
    {
        Shader shader = Shader.Find("Standard");
        if (!shader) shader = Shader.Find("Universal Render Pipeline/Lit");
        Material material = new Material(shader);
        material.color = color;
        return material;
    }
}
#endif
