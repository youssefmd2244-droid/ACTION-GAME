#if UNITY_EDITOR
using UnityEditor;
using UnityEditor.Build;
using UnityEditor.Build.Reporting;

/// <summary>
/// Ensures the generated prototype scene exists before a headless/cloud player build.
/// </summary>
public sealed class CairoCloudBuildPreprocessor : IPreprocessBuildWithReport
{
    public int callbackOrder => -1000;

    public void OnPreprocessBuild(BuildReport report)
    {
        CairoPrototypeBootstrap.CreateScene();
        if (EditorBuildSettings.scenes.Length == 0 ||
            !EditorBuildSettings.scenes[0].enabled ||
            EditorBuildSettings.scenes[0].path != "Assets/Scenes/CairoPrototype.unity")
        {
            throw new BuildFailedException("Cairo Shadows prototype scene was not registered in Build Settings.");
        }

        PlayerSettings.applicationIdentifier = "com.cairoshadows.prototype";
    }
}
#endif
