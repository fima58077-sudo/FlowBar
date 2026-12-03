#import <UIKit/UIKit.h>
#import <objc/runtime.h>

static NSString * const FBPath = @"/var/mobile/Library/Preferences/com.romastudio.flowbar.plist";

static NSDictionary *FBSettings(void) {
    NSDictionary *settings = [NSDictionary dictionaryWithContentsOfFile:FBPath];
    return settings ?: @{};
}

static BOOL FBEnabled(void) {
    id value = FBSettings()[@"enabled"];
    return value ? [value boolValue] : YES;
}

static UIColor *FBAccent(void) {
    NSDictionary *s = FBSettings();
    CGFloat r = [s[@"red"] respondsToSelector:@selector(doubleValue)] ? [s[@"red"] doubleValue] : 0.42;
    CGFloat g = [s[@"green"] respondsToSelector:@selector(doubleValue)] ? [s[@"green"] doubleValue] : 0.34;
    CGFloat b = [s[@"blue"] respondsToSelector:@selector(doubleValue)] ? [s[@"blue"] doubleValue] : 0.82;
    return [UIColor colorWithRed:MIN(1, MAX(0, r))
                           green:MIN(1, MAX(0, g))
                            blue:MIN(1, MAX(0, b)) alpha:1];
}

static CGFloat FBRadius(void) {
    id value = FBSettings()[@"radius"];
    CGFloat radius = value ? [value doubleValue] : 20.0;
    return MIN(32.0, MAX(8.0, radius));
}

static BOOL FBLooksLikeCC(UIView *view) {
    NSString *className = NSStringFromClass(view.class).lowercaseString;
    return [className containsString:@"controlcenter"] ||
           [className hasPrefix:@"ccui"] ||
           [className containsString:@"module"];
}

static void FBStyle(UIView *view) {
    if (!FBEnabled() || !FBLooksLikeCC(view)) return;

    NSString *name = NSStringFromClass(view.class).lowercaseString;
    if ([name containsString:@"background"] ||
        [name containsString:@"container"] ||
        [name containsString:@"module"] ||
        [name containsString:@"plate"]) {
        view.layer.cornerRadius = FBRadius();
        view.layer.masksToBounds = YES;
        if (@available(iOS 13.0, *)) {
            view.backgroundColor = [FBAccent() colorWithAlphaComponent:0.22];
        }
    }

    if ([view isKindOfClass:UIButton.class]) {
        ((UIButton *)view).tintColor = FBAccent();
    }
}

static void FBScan(UIView *view, NSUInteger depth) {
    if (!view || depth > 10) return;
    FBStyle(view);
    for (UIView *child in view.subviews) {
        FBScan(child, depth + 1);
    }
}

%hook UIView
- (void)didMoveToWindow {
    %orig;
    if (!self.window || !FBEnabled()) return;
    dispatch_async(dispatch_get_main_queue(), ^{
        FBScan(self, 0);
    });
}
%end

%ctor {
    @autoreleasepool {
        if (@available(iOS 13.0, *)) {
            // The tweak only styles views whose runtime class resembles Control Center.
            // No private methods are called.
        }
    }
}
