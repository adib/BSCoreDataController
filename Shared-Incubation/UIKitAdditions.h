//
//  UIKitAdditions.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 18-07-13.
//
//

#import <UIKit/UIKit.h>

@interface UIView (UIKitAdditions)

-(BOOL) recurseSubviewsWithBlock:(BOOL (^_Nonnull)(UIView*  _Nullable currentView)) visitor;

@end

/**
 Creates a blank UIWindow for alert view controller.
 */
UIWindow* _Nonnull BSNewAlertWindow_old(void);

/**
 Creates a blank UIWindow for alert view controller (iOS 13 and newer).
 */
API_AVAILABLE(ios(13.0))
UIWindow* _Nonnull BSNewAlertWindow(UIWindowScene* _Nullable scene);




