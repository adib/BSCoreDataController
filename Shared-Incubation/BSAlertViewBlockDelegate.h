//
//  BSAlertViewBlockDelegate.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 25-12-13.
//  Copyright (c) 2013 Basil Salad Software. All rights reserved.
//

#import <UIKit/UIKit.h>

/**
 Adapts UIAlertViewDelegate protocol into a block-friendly interface.
 */
@interface BSAlertViewBlockDelegate : NSObject<UIAlertViewDelegate>

/**
 Designated initializer.
 */
-(id) initWithAlertView:(UIAlertView*) alertView;

@property (nonatomic,strong) void(^clickedButtonAtIndexBlock)(UIAlertView* alertView,NSInteger buttonIndex);
@property (nonatomic,strong) void(^alertViewCancelBlock)(UIAlertView* alertView);
@property (nonatomic,strong) void(^willPresentAlertViewBlock)(UIAlertView* alertView);
@property (nonatomic,strong) void(^didPresentAlertViewBlock)(UIAlertView* alertView);

@property (nonatomic,strong) void(^willDismissWithButtonIndexBlock)(UIAlertView* alertView,NSInteger buttonIndex);
@property (nonatomic,strong) void(^didDismissWithButtonIndexBlock)(UIAlertView* alertView,NSInteger buttonIndex);

@property (nonatomic,strong) BOOL(^alertViewShouldEnableFirstOtherButtonBlock)(UIAlertView* alertView);

@end
