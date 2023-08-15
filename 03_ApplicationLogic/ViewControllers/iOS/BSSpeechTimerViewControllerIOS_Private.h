//
//  BSSpeechTimerViewControllerIOS_Protected.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 01-07-13.
//
//

#import "BSSpeechTimerViewControllerIOS.h"
#import "BSAdvertisingManager.h"
#import "BSSpeechTimerPresenter.h"

@class BSOverlayView;

@interface BSSpeechTimerViewControllerIOS ()<BSAdvertisingManagerDelegate, BSSpeechTimerPresenterOutput>

@property (nonatomic,strong,readonly) BSOverlayView* overlayView;

//@property (nonatomic,strong) UILabel* timerIndicatorGreenLabel;
//@property (nonatomic,strong) UILabel* timerIndicatorYellowLabel;
//@property (nonatomic,strong) UILabel* timerIndicatorRedLabel;

@property (nonatomic,strong,readonly) BSTimeIntervalView* timerIndicatorGreenLabel;
@property (nonatomic,strong,readonly) BSTimeIntervalView* timerIndicatorYellowLabel;
@property (nonatomic,strong,readonly) BSTimeIntervalView* timerIndicatorRedLabel;

@property (nonatomic,strong) BSTimeIntervalView* timerProgressStopLabel;

@property (nonatomic, strong) NSLayoutConstraint* overlayViewBottomConstraint;


-(BSTimeIntervalView*) newTimerIndicatorLabel;

/**
 Maps `BSSpeechTimerControlButtonState` to `NSString` of button labels.
 */

@property (nonatomic, readonly) NSDictionary* timerControlButtonTitles;

-(CGSize) calculateMinimumTimerControlSizeForButton:(UIButton*) button;

-(CGSize) calculateMinimumButtonSizeForLabel:(NSString*) label;

@property (nonatomic, readonly) NSString* speechTypeSelectionButtonTitle;

@property (nonatomic, readonly) NSString* flagTriggerButtonTitle;

@end
