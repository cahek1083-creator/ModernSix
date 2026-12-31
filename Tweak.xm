#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>

// ModernSix bootstrap.
// Keep the first release conservative: only initialize inside SpringBoard.
// Visual hooks will be added in small, testable groups for iOS 6.1.6.

%ctor {
    @autoreleasepool {
        if ([[[NSBundle mainBundle] bundleIdentifier] isEqualToString:@"com.apple.springboard"]) {
            NSLog(@"[ModernSix] Loaded on SpringBoard (iOS %@)",
                  [[UIDevice currentDevice] systemVersion]);
        }
    }
}
