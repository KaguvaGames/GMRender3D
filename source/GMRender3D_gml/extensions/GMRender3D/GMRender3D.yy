{
  "$GMExtension": "",
  "%Name": "GMRender3D",
  "androidactivityinject": null,
  "androidclassname": "GMRender3D",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "Kaguva Games",
  "classname": "GMRender3D",
  "copyToTargets": -1,
  "description": "3D scenes for GameMaker with Google Filament, or with GameMaker\u0027s own shaders",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMRender3D.ext",
      "final": "",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "____render3d_set_graphics",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____render3d_set_graphics",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____render3d_set_graphics",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__render3d_set_files",
          "argCount": 2,
          "args": [
            1,
            1
          ],
          "documentation": "@param {String} working_folder\n@param {String} save_folder\n@returns {Real}",
          "externalName": "__EXT_NATIVE____render3d_set_files",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__render3d_set_files",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__render3d_init",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} path\n@returns {Real}",
          "externalName": "__EXT_NATIVE____render3d_init",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__render3d_init",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__render3d_supports",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} path\n@returns {Real}",
          "externalName": "__EXT_NATIVE____render3d_supports",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__render3d_supports",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_shutdown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_is_ready",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_is_ready",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_is_ready",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_get_path",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_get_path",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_get_path",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__render3d_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_get_card",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__render3d_get_card",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_get_card",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__render3d_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_last_error_code",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_last_error_code",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_last_error_code",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_is_valid",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_is_valid",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_is_valid",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_handle_kind",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_handle_kind",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_handle_kind",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_update",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} seconds\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_update",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_update",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_get_stat",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} stat\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_get_stat",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_get_stat",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__render3d_prepare",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_prepare",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__render3d_prepare",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_scene_create",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_scene_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_scene_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_scene_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} scene\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_scene_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_scene_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_scene_set",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} scene\n@param {Real} param\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_scene_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_scene_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_scene_get",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} scene\n@param {Real} param\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_scene_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_scene_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_scene_set_sky_colors",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} scene\n@param {Real} top\n@param {Real} horizon\n@param {Real} ground\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_scene_set_sky_colors",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_scene_set_sky_colors",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_scene_load_sky",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} scene\n@param {String} path\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_scene_load_sky",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_scene_load_sky",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__render3d_scene_load_sky_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_scene_load_sky_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__render3d_scene_load_sky_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__render3d_scene_raycast",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_scene_raycast",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__render3d_scene_raycast",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_model_load",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} path\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_model_load",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_model_load",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__render3d_model_load_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_model_load_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__render3d_model_load_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__render3d_model_load_async",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_model_load_async",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__render3d_model_load_async",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_model_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} model\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_model_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_model_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__render3d_model_get_info",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} model\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_model_get_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__render3d_model_get_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__render3d_model_get_bounds",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} model\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_model_get_bounds",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__render3d_model_get_bounds",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_model_get_clip_name",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} model\n@param {Real} clip\n@returns {String}",
          "externalName": "__EXT_NATIVE__render3d_model_get_clip_name",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_model_get_clip_name",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_model_get_clip_seconds",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} model\n@param {Real} clip\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_model_get_clip_seconds",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_model_get_clip_seconds",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_model_find_clip",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} model\n@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_model_find_clip",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_model_find_clip",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_model_get_material",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} model\n@param {Real} index\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_model_get_material",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_model_get_material",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_model_find_material",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} model\n@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_model_find_material",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_model_find_material",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_mesh_create_box",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} size_x\n@param {Real} size_y\n@param {Real} size_z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_mesh_create_box",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_mesh_create_box",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_mesh_create_sphere",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} radius\n@param {Real} segments\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_mesh_create_sphere",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_mesh_create_sphere",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_mesh_create_plane",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} size_x\n@param {Real} size_y\n@param {Real} repeat_x\n@param {Real} repeat_y\n@param {Real} parts\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_mesh_create_plane",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_mesh_create_plane",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_mesh_create_cylinder",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} radius_bottom\n@param {Real} radius_top\n@param {Real} height\n@param {Real} segments\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_mesh_create_cylinder",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_mesh_create_cylinder",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_mesh_create_capsule",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} radius\n@param {Real} height\n@param {Real} segments\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_mesh_create_capsule",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_mesh_create_capsule",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_mesh_create_torus",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} radius\n@param {Real} tube\n@param {Real} segments\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_mesh_create_torus",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_mesh_create_torus",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__render3d_mesh_create_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_mesh_create_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__render3d_mesh_create_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__render3d_mesh_update",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_mesh_update",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__render3d_mesh_update",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_mesh_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} mesh\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_mesh_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_mesh_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__render3d_mesh_get_bounds",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} mesh\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_mesh_get_bounds",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__render3d_mesh_get_bounds",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_node_create",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} scene\n@param {Real} parent\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_node_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_node_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_node_create_model",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} scene\n@param {Real} model\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_node_create_model",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_node_create_model",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_node_create_mesh",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} scene\n@param {Real} mesh\n@param {Real} material\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_node_create_mesh",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_node_create_mesh",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_node_create_light",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} scene\n@param {Real} kind\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_node_create_light",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_node_create_light",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__render3d_node_create_many",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_node_create_many",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__render3d_node_create_many",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_node_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} node\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_node_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_node_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_node_set_position",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} node\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_node_set_position",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_node_set_position",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_node_set_rotation",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} node\n@param {Real} xrotation\n@param {Real} yrotation\n@param {Real} zrotation\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_node_set_rotation",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_node_set_rotation",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_node_set_quaternion",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} node\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} w\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_node_set_quaternion",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_node_set_quaternion",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_node_set_scale",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} node\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_node_set_scale",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_node_set_scale",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_node_set_transform",
          "argCount": 10,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} node\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} xrotation\n@param {Real} yrotation\n@param {Real} zrotation\n@param {Real} xscale\n@param {Real} yscale\n@param {Real} zscale\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_node_set_transform",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_node_set_transform",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_node_look_at",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} node\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_node_look_at",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_node_look_at",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_node_set_extra_rotation",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} node\n@param {Real} xrotation\n@param {Real} yrotation\n@param {Real} zrotation\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_node_set_extra_rotation",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_node_set_extra_rotation",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_node_set_motion",
          "argCount": 7,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} node\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} spin_x\n@param {Real} spin_y\n@param {Real} spin_z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_node_set_motion",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_node_set_motion",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_node_set",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} node\n@param {Real} param\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_node_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_node_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_node_get",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} node\n@param {Real} param\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_node_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_node_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__render3d_node_to_world",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_node_to_world",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__render3d_node_to_world",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_node_set_parent",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} node\n@param {Real} parent\n@param {Real} keep\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_node_set_parent",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_node_set_parent",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_node_get_parent",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} node\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_node_get_parent",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_node_get_parent",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_node_get_scene",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} node\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_node_get_scene",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_node_get_scene",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_node_count_children",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} node\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_node_count_children",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_node_count_children",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_node_get_child",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} node\n@param {Real} index\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_node_get_child",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_node_get_child",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_node_find",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} node\n@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_node_find",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_node_find",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_node_get_name",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} node\n@returns {String}",
          "externalName": "__EXT_NATIVE__render3d_node_get_name",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_node_get_name",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_node_set_name",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} node\n@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_node_set_name",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_node_set_name",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__render3d_node_get_bounds",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} node\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_node_get_bounds",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__render3d_node_get_bounds",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_node_set_material",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} node\n@param {Real} part\n@param {Real} material\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_node_set_material",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_node_set_material",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_node_get_material",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} node\n@param {Real} part\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_node_get_material",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_node_get_material",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_node_set_morph",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} node\n@param {Real} index\n@param {Real} weight\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_node_set_morph",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_node_set_morph",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_node_find_morph",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} node\n@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_node_find_morph",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_node_find_morph",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__render3d_nodes_set_transforms",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_nodes_set_transforms",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__render3d_nodes_set_transforms",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__render3d_nodes_set_motions",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_nodes_set_motions",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__render3d_nodes_set_motions",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__render3d_nodes_write_matrices",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_nodes_write_matrices",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__render3d_nodes_write_matrices",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_anim_play",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} node\n@param {Real} clip\n@param {Real} loop\n@param {Real} speed\n@param {Real} fade\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_anim_play",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_anim_play",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_anim_stop",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} node\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_anim_stop",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_anim_stop",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_anim_set",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} node\n@param {Real} param\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_anim_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_anim_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_anim_get",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} node\n@param {Real} param\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_anim_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_anim_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__render3d_anim_on_end",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_anim_on_end",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__render3d_anim_on_end",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_light_set",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} node\n@param {Real} param\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_light_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_light_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_light_get",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} node\n@param {Real} param\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_light_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_light_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_light_set_color",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} node\n@param {Real} color\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_light_set_color",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_light_set_color",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_material_create",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} kind\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_material_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_material_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_material_clone",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} material\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_material_clone",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_material_clone",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_material_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} material\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_material_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_material_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_material_set",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} material\n@param {Real} param\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_material_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_material_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_material_get",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} material\n@param {Real} param\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_material_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_material_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_material_set_color",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} material\n@param {Real} param\n@param {Real} color\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_material_set_color",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_material_set_color",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_material_set_texture",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} material\n@param {Real} picture\n@param {Real} texture\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_material_set_texture",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_material_set_texture",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_texture_load",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} path\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_texture_load",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_texture_load",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__render3d_texture_load_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_texture_load_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__render3d_texture_load_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__render3d_texture_create",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_texture_create",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__render3d_texture_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__render3d_texture_update",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_texture_update",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__render3d_texture_update",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_texture_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} texture\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_texture_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_texture_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_texture_set_sampling",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} texture\n@param {Real} repeats\n@param {Real} smooth\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_texture_set_sampling",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_texture_set_sampling",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_view_create",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} scene\n@param {Real} width\n@param {Real} height\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_view_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_view_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__render3d_view_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} view\n@returns {Real}",
          "externalName": "__EXT_NATIVE____render3d_view_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__render3d_view_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_view_set_size",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} view\n@param {Real} width\n@param {Real} height\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_view_set_size",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_view_set_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_view_get_width",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} view\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_view_get_width",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_view_get_width",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_view_get_height",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} view\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_view_get_height",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_view_get_height",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_view_get_scene",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} view\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_view_get_scene",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_view_get_scene",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_view_set_scene",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} view\n@param {Real} scene\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_view_set_scene",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_view_set_scene",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_view_set_camera",
          "argCount": 7,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} view\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} to_x\n@param {Real} to_y\n@param {Real} to_z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_view_set_camera",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_view_set_camera",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_view_set_up",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} view\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_view_set_up",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_view_set_up",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_view_set_camera_node",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} view\n@param {Real} node\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_view_set_camera_node",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_view_set_camera_node",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_view_set_lens",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} view\n@param {Real} angle\n@param {Real} near_distance\n@param {Real} far_distance\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_view_set_lens",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_view_set_lens",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_view_set_ortho",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} view\n@param {Real} height\n@param {Real} near_distance\n@param {Real} far_distance\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_view_set_ortho",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_view_set_ortho",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_view_set",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} view\n@param {Real} param\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_view_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_view_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_view_get",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} view\n@param {Real} param\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_view_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_view_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_view_set_color",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} view\n@param {Real} param\n@param {Real} color\n@param {Real} alpha\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_view_set_color",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_view_set_color",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "render3d_view_set_quality",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} view\n@param {Real} quality\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_view_set_quality",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "render3d_view_set_quality",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__render3d_view_to_screen",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_view_to_screen",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__render3d_view_to_screen",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__render3d_view_to_ray",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_view_to_ray",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__render3d_view_to_ray",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__render3d_view_pick",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_view_pick",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__render3d_view_pick",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__render3d_view_write_matrices",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__render3d_view_write_matrices",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__render3d_view_write_matrices",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__render3d_view_render",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} view\n@returns {Real}",
          "externalName": "__EXT_NATIVE____render3d_view_render",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__render3d_view_render",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__render3d_view_blit",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} view\n@returns {Real}",
          "externalName": "__EXT_NATIVE____render3d_view_blit",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__render3d_view_blit",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____render3d_light_frame",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____render3d_light_frame",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____render3d_light_frame",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____render3d_light_mesh",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____render3d_light_mesh",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____render3d_light_mesh",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____render3d_light_material",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____render3d_light_material",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____render3d_light_material",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____render3d_light_texture",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____render3d_light_texture",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____render3d_light_texture",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____render3d_light_sky",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____render3d_light_sky",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____render3d_light_sky",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMRender3D_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMRender3D_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMRender3D_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMRender3D_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMRender3D_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMRender3D_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMRender3D.js",
          "name": "GMRender3D.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        },
        {
          "$GMProxyFile": "",
          "%Name": "GMRender3D.dll",
          "name": "GMRender3D.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMRender3D.dylib",
          "name": "libGMRender3D.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMRender3D.so",
          "name": "libGMRender3D.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "Metal.framework",
      "embed": 0,
      "name": "Metal.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    },
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "CoreVideo.framework",
      "embed": 0,
      "name": "CoreVideo.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    },
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "IOSurface.framework",
      "embed": 0,
      "name": "IOSurface.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    },
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "QuartzCore.framework",
      "embed": 0,
      "name": "QuartzCore.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    },
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "OpenGLES.framework",
      "embed": 0,
      "name": "OpenGLES.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMRender3D.xcframework",
      "embed": 0,
      "name": "GMRender3D.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    },
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMRender3DCore.xcframework",
      "embed": 1,
      "name": "GMRender3DCore.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMRender3D",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMRender3D",
    "path": "folders/GMRender3D.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}