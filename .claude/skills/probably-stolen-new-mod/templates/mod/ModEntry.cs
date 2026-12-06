using UnityEngine;

namespace {{PROJECT}}
{
    // The loader finds the one class implementing IMod, then calls Init and OnEnable,
    // all in the main menu: no save is loaded yet, so do not touch game state here.
    public class ModEntry : IMod
    {
        public const string ModId = "{{MOD_ID}}";   // must match <ID> in manifest.xml (a test checks)
        ModLog log;

        public void Init(ModManifest manifest)
        {
            log = new ModLog(manifest);
            log.Log("Hello from {{DISPLAY_NAME}}!");
        }

        public void OnEnable()
        {
            // Register hooks, items, debug buttons here.
            log.Log("Enabled.");
        }

        public void OnDisable()
        {
            // Undo everything OnEnable did.
            log.Log("Disabled.");
        }
    }
}
