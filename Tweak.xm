#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>
#import <dispatch/dispatch.h>

// ModernSix 0.2.1: conservative UIKit appearance pass.
// Keep this limited to SpringBoard on iOS 6.

static UIColor *MSAccentColor(void) {
    return [UIColor colorWithRed:0.12 green:0.48 blue:0.88 alpha:1.0];
}

static void MSApplyAppearance(void) {
    UIColor *accent = MSAccentColor();

    [[UINavigationBar appearance] setTintColor:accent];
    [[UIToolbar appearance] setTintColor:accent];
    [[UITabBar appearance] setTintColor:accent];
    [[UISegmentedControl appearance] setTintColor:accent];

    NSLog(@"[ModernSix] Applied iOS 6-compatible accent styling");
}

%ctor {
    @autoreleasepool {
        NSString *version = [[UIDevice currentDevice] systemVersion];
        NSString *bundleID = [[NSBundle mainBundle] bundleIdentifier];

        if ([bundleID isEqualToString:@"com.apple.springboard"] &&
            [version hasPrefix:@"6."]) {
            NSLog(@"[ModernSix] Loaded on SpringBoard (iOS %@)", version);
            dispatch_async(dispatch_get_main_queue(), ^{
                MSApplyAppearance();
            });
        }
    }
}
