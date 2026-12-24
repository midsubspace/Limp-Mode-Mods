# Mock regression tests

Copy this directory to a temporary Godot 4.8 project, copy `career_storage_repair/main.gd` to the temporary project as `main.gd`, then run `godot --headless --path <temp> --editor --import --quit` and `godot --headless --path <temp>`. Native dependencies are minimal authored stubs, not game source. These tests do not run LIMP MODE or prove real disk persistence. Exit code 0 indicates all assertions passed.
