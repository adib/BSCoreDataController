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


UIWindow* BSNewAlertWindow() {
    // UIAlertView is deprecated on iOS 9.
    // we use UIAlertController instead with a blank parent view controller.
    // http://stackoverflow.com/a/34960609/199360
    UIScreen* screen = [UIScreen mainScreen];
    UIWindow* alertWindow = [[UIWindow alloc] initWithFrame:[screen bounds]];
    alertWindow.screen = screen;
    alertWindow.rootViewController = [UIViewController new];
    alertWindow.windowLevel = UIWindowLevelAlert + 1;
    return alertWindow;
}
