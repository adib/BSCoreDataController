//
//  UIKitAdditions.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 18-07-13.
//
//

#import <UIKit/UIKit.h>

@interface UIView (UIKitAdditions)

-(BOOL) recurseSubviewsWithBlock:(BOOL (^)(UIView* currentView)) visitor;

@end

/**
 Creates a blank UIWindow for alert view controller.
 */
UIWindow* BSNewAlertWindow(void);
