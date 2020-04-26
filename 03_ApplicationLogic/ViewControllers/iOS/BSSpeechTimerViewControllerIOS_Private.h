//
//  BSSpeechTimerViewControllerIOS_Protected.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 01-07-13.
//
//

#import "BSSpeechTimerViewControllerIOS.h"
#import "BSAdvertisingManager.h"
#import "BSSpeechTimerPresenterIOS.h"

@class BSOverlayView;

@interface BSSpeechTimerViewControllerIOS ()<BSAdvertisingManagerDelegate, BSSpeechTimerPresenterOutput>

@property (nonatomic,strong,readonly) BSOverlayView* overlayView;

@property (nonatomic,strong) UILabel* timerIndicatorGreenLabel;
@property (nonatomic,strong) UILabel* timerIndicatorYellowLabel;
@property (nonatomic,strong) UILabel* timerIndicatorRedLabel;

-(void) updateTimerLightsText:(NSNotification*) notification;

//@property (nonatomic) BOOL showingAdView;

@end
