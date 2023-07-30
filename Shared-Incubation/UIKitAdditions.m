//
//  UIKitAdditions.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 18-07-13.
//
//

#import "UIKitAdditions.h"

@implementation UIView (UIKitAdditions)

-(BOOL) recurseSubviewsWithBlock:(BOOL (^)(UIView*)) visitor
{
    if (visitor(self)) {
        for (UIView* subview in self.subviews) {
            if(![subview recurseSubviewsWithBlock:visitor]) {
                return NO;
            }
        }
        return YES;
    }
    return NO;
}

@end


void BSSetupAlertWindow(UIWindow* alertWindow) {
    alertWindow.rootViewController = [UIViewController new];
    alertWindow.windowLevel = UIWindowLevelAlert + 1;
}

UIWindow* BSNewAlertWindow_old(void) {
    // UIAlertView is deprecated on iOS 9.
    // we use UIAlertController instead with a blank parent view controller.
    // http://stackoverflow.com/a/34960609/199360
    UIScreen* screen = [UIScreen mainScreen];
    UIWindow* alertWindow = [[UIWindow alloc] initWithFrame:[screen bounds]];
    /*
     Use UIWindowScene on apps adopting UIScene lifecycle
    ```
     Error in UIKit client: -[UIWindow setScreen:] should not be called if the client adopts UIScene lifecycle. Call -[UIWindow setWindowScene:] instead.
    ```
     */
    alertWindow.screen = screen;
    BSSetupAlertWindow(alertWindow);
    return alertWindow;
}

API_AVAILABLE(ios(13.0))
UIWindow* BSNewAlertWindow(UIWindowScene* presentingScene) {
    UIWindowScene* scene = presentingScene;
    if(!scene) {
        UIWindowScene* firstWindowScene = nil;
        for (UIScene* scene in UIApplication.sharedApplication.connectedScenes) {
            if([scene isKindOfClass:[UIWindowScene class]]) {
                firstWindowScene = (UIWindowScene*) scene;
                break;
            }
        }
        if(!firstWindowScene) {
            return BSNewAlertWindow_old();
        }
        scene = firstWindowScene;
    }
    const CGFloat WINDOW_EXTENT_MIN = 88;
    CGRect windowFrame;
    if (@available(iOS 15.0, *)) {
        windowFrame = scene.keyWindow.frame;
    } else {
        // Fallback on earlier versions
        windowFrame = scene.screen.bounds;
    }
    if(windowFrame.size.width < WINDOW_EXTENT_MIN) {
        windowFrame.size.width = WINDOW_EXTENT_MIN;
    }
    if(windowFrame.size.height < WINDOW_EXTENT_MIN) {
        windowFrame.size.height = WINDOW_EXTENT_MIN;
    }

    
    // UIAlertView is deprecated on iOS 9.
    // we use UIAlertController instead with a blank parent view controller.
    // http://stackoverflow.com/a/34960609/199360
    UIWindow* alertWindow = [[UIWindow alloc] initWithFrame:windowFrame];
    
    
    /*
     Use UIWindowScene on apps adopting UIScene lifecycle
    ```
     Error in UIKit client: -[UIWindow setScreen:] should not be called if the client adopts UIScene lifecycle. Call -[UIWindow setWindowScene:] instead.
    ```
     */

    alertWindow.windowScene = scene;
    BSSetupAlertWindow(alertWindow);
    return alertWindow;
}
