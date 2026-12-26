#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <objc/runtime.h>

// No NSString literals: clang 23 + ld64.lld rejects __cfstring relocations
// for arm64e, so strings are built from C strings instead.
static NSString *S(const char *s) { return [NSString stringWithUTF8String:s]; }
static NSString *spoofVersion(void) { return S("494.0.1"); }

static id (*orig_objectForInfoDictionaryKey)(id, SEL, NSString *);
static NSDictionary * (*orig_infoDictionary)(id, SEL);
static void (*orig_present)(id, SEL, UIViewController *, BOOL, void (^)(void));

static BOOL isMainBundle(id self) { return self == [NSBundle mainBundle]; }

static id swizzled_objectForInfoDictionaryKey(id self, SEL _cmd, NSString *key) {
    if (isMainBundle(self) && [key isEqualToString:S("CFBundleShortVersionString")]) return spoofVersion();
    return orig_objectForInfoDictionaryKey(self, _cmd, key);
}
static NSDictionary *swizzled_infoDictionary(id self, SEL _cmd) {
    NSDictionary *dict = orig_infoDictionary(self, _cmd);
    if (isMainBundle(self) && dict) {
        NSMutableDictionary *copy = [dict mutableCopy];
        copy[S("CFBundleShortVersionString")] = spoofVersion();
        return [copy copy];
    }
    return dict;
}
static void swizzled_present(id self, SEL _cmd, UIViewController *vc, BOOL animated, void (^completion)(void)) {
    if ([vc isKindOfClass:[UIAlertController class]]) {
        UIAlertController *alert = (UIAlertController *)vc;
        NSString *text = [[(alert.title ?: S("")) stringByAppendingString:S(" ")]
                          stringByAppendingString:(alert.message ?: S(""))];
        BOOL mentionsUpdateStrava = [text localizedCaseInsensitiveContainsString:S("update")] &&
                                    [text localizedCaseInsensitiveContainsString:S("strava")];
        BOOL mentionsOutdated = [text localizedCaseInsensitiveContainsString:S("outdated version")];
        if (mentionsUpdateStrava || mentionsOutdated) {
            if (completion) completion();
            return;
        }
    }
    orig_present(self, _cmd, vc, animated, completion);
}
__attribute__((constructor))
static void init(void) {
    @autoreleasepool {
        Method m1 = class_getInstanceMethod([NSBundle class], @selector(objectForInfoDictionaryKey:));
        if (m1) { orig_objectForInfoDictionaryKey = (void *)method_getImplementation(m1); method_setImplementation(m1, (IMP)swizzled_objectForInfoDictionaryKey); }
        Method m2 = class_getInstanceMethod([NSBundle class], @selector(infoDictionary));
        if (m2) { orig_infoDictionary = (void *)method_getImplementation(m2); method_setImplementation(m2, (IMP)swizzled_infoDictionary); }
        Method m3 = class_getInstanceMethod([UIViewController class], @selector(presentViewController:animated:completion:));
        if (m3) { orig_present = (void *)method_getImplementation(m3); method_setImplementation(m3, (IMP)swizzled_present); }
    }
}
