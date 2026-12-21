// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMVoiceFXInternal_ios.h"
#import "native/GMVoiceFXInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMVoiceFXInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMVoiceFXInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__voicefx_get_version
{
    return __EXT_NATIVE__voicefx_get_version();
}
- (double)__EXT_NATIVE__voicefx_is_ready
{
    return __EXT_NATIVE__voicefx_is_ready();
}
- (double)__EXT_NATIVE__voicefx_last_error_code
{
    return __EXT_NATIVE__voicefx_last_error_code();
}
- (char*)__EXT_NATIVE__voicefx_last_error
{
    return __EXT_NATIVE__voicefx_last_error();
}
- (double)__EXT_NATIVE__voicefx_get_chain_count
{
    return __EXT_NATIVE__voicefx_get_chain_count();
}
- (double)__EXT_NATIVE__voicefx_shutdown
{
    return __EXT_NATIVE__voicefx_shutdown();
}
- (double)__EXT_NATIVE__voicefx_chain_create:(double)rate arg1:(double)channels
{
    return __EXT_NATIVE__voicefx_chain_create(rate, channels);
}
- (double)__EXT_NATIVE__voicefx_chain_exists:(double)chain
{
    return __EXT_NATIVE__voicefx_chain_exists(chain);
}
- (double)__EXT_NATIVE__voicefx_chain_destroy:(double)chain
{
    return __EXT_NATIVE__voicefx_chain_destroy(chain);
}
- (double)__EXT_NATIVE__voicefx_chain_copy:(double)chain
{
    return __EXT_NATIVE__voicefx_chain_copy(chain);
}
- (double)__EXT_NATIVE__voicefx_chain_clear:(double)chain
{
    return __EXT_NATIVE__voicefx_chain_clear(chain);
}
- (double)__EXT_NATIVE__voicefx_chain_reset:(double)chain
{
    return __EXT_NATIVE__voicefx_chain_reset(chain);
}
- (double)__EXT_NATIVE__voicefx_chain_set_voice:(double)chain arg1:(double)voice
{
    return __EXT_NATIVE__voicefx_chain_set_voice(chain, voice);
}
- (double)__EXT_NATIVE__voicefx_chain_set_setting:(double)chain arg1:(double)setting arg2:(double)value
{
    return __EXT_NATIVE__voicefx_chain_set_setting(chain, setting, value);
}
- (double)__EXT_NATIVE__voicefx_chain_get_setting:(double)chain arg1:(double)setting
{
    return __EXT_NATIVE__voicefx_chain_get_setting(chain, setting);
}
- (double)__EXT_NATIVE__voicefx_chain_get_delay:(double)chain
{
    return __EXT_NATIVE__voicefx_chain_get_delay(chain);
}
- (double)__EXT_NATIVE__voicefx_chain_get_tail:(double)chain
{
    return __EXT_NATIVE__voicefx_chain_get_tail(chain);
}
- (double)__EXT_NATIVE__voicefx_chain_get_state:(double)chain arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__voicefx_chain_get_state(chain, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__voicefx_chain_get_effects:(double)chain arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__voicefx_chain_get_effects(chain, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__voicefx_effect_remove:(double)chain arg1:(double)effect
{
    return __EXT_NATIVE__voicefx_effect_remove(chain, effect);
}
- (double)__EXT_NATIVE__voicefx_effect_enable:(double)chain arg1:(double)effect arg2:(double)on
{
    return __EXT_NATIVE__voicefx_effect_enable(chain, effect, on);
}
- (double)__EXT_NATIVE__voicefx_effect_is_enabled:(double)chain arg1:(double)effect
{
    return __EXT_NATIVE__voicefx_effect_is_enabled(chain, effect);
}
- (double)__EXT_NATIVE__voicefx_effect_get_type:(double)chain arg1:(double)effect
{
    return __EXT_NATIVE__voicefx_effect_get_type(chain, effect);
}
- (double)__EXT_NATIVE__voicefx_effect_get:(double)chain arg1:(double)effect arg2:(double)param
{
    return __EXT_NATIVE__voicefx_effect_get(chain, effect, param);
}
- (double)__EXT_NATIVE__voicefx_effect_get_delay:(double)chain arg1:(double)effect
{
    return __EXT_NATIVE__voicefx_effect_get_delay(chain, effect);
}
- (double)__EXT_NATIVE__voicefx_effect_get_meter:(double)chain arg1:(double)effect
{
    return __EXT_NATIVE__voicefx_effect_get_meter(chain, effect);
}
- (double)__EXT_NATIVE__voicefx_voice_count
{
    return __EXT_NATIVE__voicefx_voice_count();
}
- (char*)__EXT_NATIVE__voicefx_voice_name:(double)voice
{
    return __EXT_NATIVE__voicefx_voice_name(voice);
}
- (double)__EXT_NATIVE__voicefx_effect_count
{
    return __EXT_NATIVE__voicefx_effect_count();
}
- (char*)__EXT_NATIVE__voicefx_effect_name:(double)type
{
    return __EXT_NATIVE__voicefx_effect_name(type);
}
- (double)__EXT_NATIVE__voicefx_effect_params:(double)type arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__voicefx_effect_params(type, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__voicefx_param_info:(double)type arg1:(double)param arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__voicefx_param_info(type, param, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE____voicefx_effect_add:(double)chain arg1:(double)type arg2:(double)index arg3:(double)enabled
{
    return __EXT_NATIVE____voicefx_effect_add(chain, type, index, enabled);
}
- (double)__EXT_NATIVE____voicefx_effect_set:(double)chain arg1:(double)effect arg2:(double)param arg3:(double)value arg4:(double)ramp
{
    return __EXT_NATIVE____voicefx_effect_set(chain, effect, param, value, ramp);
}
- (double)__EXT_NATIVE____voicefx_process:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____voicefx_process(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____voicefx_job_now:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____voicefx_job_now(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____voicefx_job_start:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____voicefx_job_start(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____voicefx_job_cancel:(double)job
{
    return __EXT_NATIVE____voicefx_job_cancel(job);
}
- (double)__EXT_NATIVE____voicefx_job_progress:(double)job
{
    return __EXT_NATIVE____voicefx_job_progress(job);
}
- (double)__EXT_NATIVE____voicefx_job_size:(double)job
{
    return __EXT_NATIVE____voicefx_job_size(job);
}
- (double)__EXT_NATIVE____voicefx_job_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____voicefx_job_read(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____voicefx_measure:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE____voicefx_measure(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE____voicefx_convert:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____voicefx_convert(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____voicefx_web_sound:(double)begin arg1:(double)first
{
    return __EXT_NATIVE____voicefx_web_sound(begin, first);
}
- (double)__EXT_NATIVE____voicefx_converted_frames:(double)frames arg1:(double)rate arg2:(double)destination_rate
{
    return __EXT_NATIVE____voicefx_converted_frames(frames, rate, destination_rate);
}
- (double)__EXT_NATIVE____voicefx_wav_info:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE____voicefx_wav_info(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__GMVoiceFX_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMVoiceFX_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMVoiceFX_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMVoiceFX_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

