{
  "$GMExtension": "",
  "%Name": "GMVoiceFX",
  "androidactivityinject": null,
  "androidclassname": "GMVoiceFX",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMVoiceFX",
  "copyToTargets": -1,
  "description": "Changes voices and other sounds: pitch and formants, speed, robot, radio, monster, noise removal, echo, reverb. Live and beforehand",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMVoiceFX.ext",
      "final": "voicefx_shutdown",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "voicefx_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__voicefx_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voicefx_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voicefx_is_ready",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__voicefx_is_ready",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voicefx_is_ready",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voicefx_last_error_code",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__voicefx_last_error_code",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voicefx_last_error_code",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voicefx_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__voicefx_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voicefx_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voicefx_get_chain_count",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__voicefx_get_chain_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voicefx_get_chain_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voicefx_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__voicefx_shutdown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voicefx_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voicefx_chain_create",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} rate\n@param {Real} channels\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voicefx_chain_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voicefx_chain_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voicefx_chain_exists",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} chain\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voicefx_chain_exists",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voicefx_chain_exists",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voicefx_chain_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} chain\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voicefx_chain_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voicefx_chain_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voicefx_chain_copy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} chain\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voicefx_chain_copy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voicefx_chain_copy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voicefx_chain_clear",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} chain\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voicefx_chain_clear",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voicefx_chain_clear",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voicefx_chain_reset",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} chain\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voicefx_chain_reset",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voicefx_chain_reset",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voicefx_chain_set_voice",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} chain\n@param {Real} voice\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voicefx_chain_set_voice",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voicefx_chain_set_voice",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voicefx_chain_set_setting",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} chain\n@param {Real} setting\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voicefx_chain_set_setting",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voicefx_chain_set_setting",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voicefx_chain_get_setting",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} chain\n@param {Real} setting\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voicefx_chain_get_setting",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voicefx_chain_get_setting",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voicefx_chain_get_delay",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} chain\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voicefx_chain_get_delay",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voicefx_chain_get_delay",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voicefx_chain_get_tail",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} chain\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voicefx_chain_get_tail",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voicefx_chain_get_tail",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voicefx_chain_get_state",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} chain\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voicefx_chain_get_state",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__voicefx_chain_get_state",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voicefx_chain_get_effects",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} chain\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voicefx_chain_get_effects",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__voicefx_chain_get_effects",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voicefx_effect_remove",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} chain\n@param {Real} effect\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voicefx_effect_remove",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voicefx_effect_remove",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voicefx_effect_enable",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} chain\n@param {Real} effect\n@param {Real} on\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voicefx_effect_enable",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voicefx_effect_enable",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voicefx_effect_is_enabled",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} chain\n@param {Real} effect\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voicefx_effect_is_enabled",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voicefx_effect_is_enabled",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voicefx_effect_get_type",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} chain\n@param {Real} effect\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voicefx_effect_get_type",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voicefx_effect_get_type",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voicefx_effect_get",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} chain\n@param {Real} effect\n@param {Real} param\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voicefx_effect_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voicefx_effect_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voicefx_effect_get_delay",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} chain\n@param {Real} effect\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voicefx_effect_get_delay",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voicefx_effect_get_delay",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voicefx_effect_get_meter",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} chain\n@param {Real} effect\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voicefx_effect_get_meter",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voicefx_effect_get_meter",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voicefx_voice_count",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__voicefx_voice_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voicefx_voice_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voicefx_voice_name",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} voice\n@returns {String}",
          "externalName": "__EXT_NATIVE__voicefx_voice_name",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voicefx_voice_name",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voicefx_effect_count",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__voicefx_effect_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voicefx_effect_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voicefx_effect_name",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} type\n@returns {String}",
          "externalName": "__EXT_NATIVE__voicefx_effect_name",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voicefx_effect_name",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voicefx_effect_params",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} type\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voicefx_effect_params",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__voicefx_effect_params",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voicefx_param_info",
          "argCount": 4,
          "args": [
            2,
            2,
            1,
            2
          ],
          "documentation": "@param {Real} type\n@param {Real} param\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voicefx_param_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__voicefx_param_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voicefx_effect_add",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} chain\n@param {Real} type\n@param {Real} index\n@param {Real} enabled\n@returns {Real}",
          "externalName": "__EXT_NATIVE____voicefx_effect_add",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__voicefx_effect_add",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voicefx_effect_set",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} chain\n@param {Real} effect\n@param {Real} param\n@param {Real} value\n@param {Real} ramp\n@returns {Real}",
          "externalName": "__EXT_NATIVE____voicefx_effect_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__voicefx_effect_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____voicefx_process",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____voicefx_process",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____voicefx_process",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____voicefx_job_now",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____voicefx_job_now",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____voicefx_job_now",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____voicefx_job_start",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____voicefx_job_start",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____voicefx_job_start",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voicefx_job_cancel",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} job\n@returns {Real}",
          "externalName": "__EXT_NATIVE____voicefx_job_cancel",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__voicefx_job_cancel",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voicefx_job_progress",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} job\n@returns {Real}",
          "externalName": "__EXT_NATIVE____voicefx_job_progress",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__voicefx_job_progress",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voicefx_job_size",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} job\n@returns {Real}",
          "externalName": "__EXT_NATIVE____voicefx_job_size",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__voicefx_job_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____voicefx_job_read",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____voicefx_job_read",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____voicefx_job_read",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____voicefx_measure",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____voicefx_measure",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____voicefx_measure",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____voicefx_convert",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____voicefx_convert",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____voicefx_convert",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voicefx_web_sound",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} begin\n@param {Real} first\n@returns {Real}",
          "externalName": "__EXT_NATIVE____voicefx_web_sound",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__voicefx_web_sound",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voicefx_converted_frames",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} frames\n@param {Real} rate\n@param {Real} destination_rate\n@returns {Real}",
          "externalName": "__EXT_NATIVE____voicefx_converted_frames",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__voicefx_converted_frames",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____voicefx_wav_info",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____voicefx_wav_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____voicefx_wav_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMVoiceFX_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMVoiceFX_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMVoiceFX_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMVoiceFX_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMVoiceFX_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMVoiceFX_queue_buffer",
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
          "%Name": "GMVoiceFX.js",
          "name": "GMVoiceFX.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        },
        {
          "$GMProxyFile": "",
          "%Name": "GMVoiceFX.dll",
          "name": "GMVoiceFX.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMVoiceFX.dylib",
          "name": "libGMVoiceFX.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMVoiceFX.so",
          "name": "libGMVoiceFX.so",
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
  "iosSystemFrameworkEntries": [],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMVoiceFX.xcframework",
      "embed": 0,
      "name": "GMVoiceFX.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "Zlib",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMVoiceFX",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMVoiceFX",
    "path": "folders/GMVoiceFX.yy"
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