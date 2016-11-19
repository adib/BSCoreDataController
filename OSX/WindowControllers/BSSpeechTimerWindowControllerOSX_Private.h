//
//  BSSpeechTimerWindowControllerOSX_Private.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 01-09-13.
//
//

@class BSTimeIntervalView;
@class BSSpeechTimerLogic;

#import "BSSpeechTimerWindowControllerOSX.h"
#import "BSTimerControlTouchBarController.h"

@interface BSSpeechTimerWindowControllerOSX ()

@property (nonatomic,readonly,strong) BSTimeIntervalView* timerIndicatorGreenLabel;
@property (nonatomic,readonly,strong) BSTimeIntervalView* timerIndicatorYellowLabel;
@property (nonatomic,readonly,strong) BSTimeIntervalView* timerIndicatorRedLabel;

@property (nonatomic,readonly,strong) BSTimeIntervalView* currentTimeView;

@property (nonatomic,weak) NSTimer* blinkTimer;

@property (nonatomic) BOOL blinkActive;

-(NSTextField*) newDisplayLabel;
-(BSTimeIntervalView*) newTimerIndicatorLabel;

-(void) updateTimerLightsText:(NSNotification*) notification;
-(void) updateTimerDisplay:(NSNotification*) notification;
-(void) updateTimeMark:(NSNotification*) notification;
-(void) dataAvailable:(NSNotification*) notification;

-(void) updateButtonTexts:(NSNotification*) notification;

+(NSDictionary*) labelBindingOptions;

-(BSTimerControlTouchBarController*) newTouchBarController;

@property (nonatomic,strong,readonly) BSTimerControlTouchBarController*  touchBarController;

@end
