//
//  BSSpeechTimerViewControllerIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 29-06-13.
//
//
#import <QuartzCore/QuartzCore.h>
#import <AudioToolbox/AudioToolbox.h>
#import "SpeechTimerConstants.h"
#import "BSSpeechTimerDataController.h"
#import "BSSpeechTimerLogic.h"
#import "BSSpeechTimerMemento.h"
#import "BSTimeIntervalView.h"
#import "FoundationAdditions.h"
#import "UIKitAdditions.h"
#import "BSUserInterfaceDefaults.h"
#import "BSSpeechTimerViewControllerIOS.h"
#import "BSSpeechTypeSelectionViewControllerIOS.h"
#import "BSSpeechLog.h"
#import "BSSpeechType.h"
#import "UIExtras.h"

//const NSTimeInterval BSSpeechTimeMarkColorChangeAnimationInterval = 0.3;
//const NSTimeInterval BSSpeechTimerTimeMarkBlinkInterval = 0.8;

NSString* const BSSpeechTypeSelectionNavigationControllerRestorationID = @"BSSpeechTypeSelectionNavigationControllerRestorationID";

@interface BSSpeechTimerViewControllerIOS ()<UIAccelerometerDelegate>

@property (nonatomic,strong) UIFont* timerControlFont;

@property (nonatomic,weak) NSTimer* blinkTimer;

@property (nonatomic) BOOL blinkActive;

@end

@implementation BSSpeechTimerViewControllerIOS {
    SystemSoundID _alarmSoundID;
	SystemSoundID _warningSoundID;
}

-(void) showSelectSpeechTypeAlert
{
	UIAlertView* alert = [[UIAlertView alloc]
						   initWithTitle:nil
						   message:NSLocalizedString(@"Please configure the timer by tapping the Speech Type button.",@"Speech Type button")
						   delegate:nil
						   cancelButtonTitle:@"OK"
						   otherButtonTitles:nil];
	[alert show];
}


-(void) button:(UIButton*) button setSpeechTimerControlState:(BSSpeechTimerControlButtonState) state
{
    switch (state) {
        case BSSpeechTimerControlButtonStateStart:
            [button setTitle:NSLocalizedString(@"Start",@"Button Label") forState:UIControlStateNormal];
            break;
        case BSSpeechTimerControlButtonStateStop:
            [button setTitle:NSLocalizedString(@"Stop",@"Button Label") forState:UIControlStateNormal];
            break;
        case BSSpeechTimerControlButtonStatePause:
            [button setTitle:NSLocalizedString(@"Pause",@"Button Label") forState:UIControlStateNormal];
            break;
        case BSSpeechTimerControlButtonStateResume:
            [button setTitle:NSLocalizedString(@"Resume",@"Button Label") forState:UIControlStateNormal];
            break;
        case BSSpeechTimerControlButtonStateReset:
            [button setTitle:NSLocalizedString(@"Reset",@"Button Label") forState:UIControlStateNormal];
            break;
        default:
            [button setTitle:@"" forState:UIControlStateNormal];
            break;
    }
}

/*
+(NSDictionary*) oratorNameStringAttributes
{
    static NSDictionary* attributes;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSFontAttributeName : [UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline],
        
    });
    return attributes;
}
*/

-(void) updateSpeechTypeSelection
{
    BSSpeechTypeSelectionViewControllerIOS* ctrl = self.speechTypeSelectionViewController;
    if (ctrl) {
        BSSpeechTimerLogic* timerLogic = self.speechTimerLogic;
        BSSpeechType* selectedSpeechType = ctrl.selectedSpeechType;
        if (selectedSpeechType && ctrl.selectedSpeechTypeChanged) {
            timerLogic.speechType = selectedSpeechType;
        }
        if (ctrl.selectedOratorNameChanged) {
            [timerLogic setOratorName:ctrl.selectedOratorName addressBookRecordID:@(ctrl.selectedOratorRecordID)];
        }
        self.speechTypeSelectionViewController = nil;
    }
}


#pragma mark Factories

-(BSSpeechTypeSelectionViewControllerIOS*) newSpeechTypeSelectionViewController
{
    BSSpeechTimerLogic* timerLogic = self.speechTimerLogic;
    BSSpeechTypeSelectionViewControllerIOS* selectionCtrl = [BSSpeechTypeSelectionViewControllerIOS new];
    selectionCtrl.managedObjectContext = timerLogic.managedObjectContext;
    selectionCtrl.title = NSLocalizedString(@"Select Speech Type", @"Control Title");
    selectionCtrl.selectedSpeechType = timerLogic.speechType;
    selectionCtrl.selectedOratorName = timerLogic.speechLog.oratorName;
    return selectionCtrl;
}


-(UILabel*) newTimerIndicatorLabel
{
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    UILabel* label = [UILabel new];
    label.layer.cornerRadius = [params[@"timerIndicatorRoundedRectRadius"] floatValue];
    label.textAlignment = NSTextAlignmentCenter;
    label.numberOfLines = 1;
    label.adjustsFontSizeToFitWidth = YES;
    label.font = [[UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline] fontWithSize:[params[@"timerIndicatorFontHeight"] floatValue]];
    return label;
}


-(UIButton*) newButton
{
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    UIButton* button = [UIButton buttonWithType:UIButtonTypeSystem];
    button.backgroundColor = params[@"defaultButtonBackgroundColor"];
    button.titleLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];
    return button;
}


#pragma mark Notification Handlers

-(void) updateButtonTexts:(NSNotification*) notification
{
    BSSpeechTimerLogic* logic = self.speechTimerLogic;
    if (notification && notification.object != logic) {
        return;
    }
    //BSSpeechTimerLogicUpdateButtonTextsNotification
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    [self button:self.startButton setSpeechTimerControlState:logic.greenButtonState];
    [self button:self.stopButton setSpeechTimerControlState:logic.redButtonState];

    // prevent auto-create
    if (_speechTypeSelectionButton) {
        BSSpeechLog* speechLog = logic.speechLog;
        
        // construct speech type
        NSDictionary* speechTypeAttributes = @{
                                               NSFontAttributeName : [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline],
                                               NSForegroundColorAttributeName : self.view.window.tintColor,
                                               };
        NSMutableAttributedString* speechTypeString = [[NSMutableAttributedString alloc] initWithString:BSNotNilString(speechLog.speechTypeName) attributes:speechTypeAttributes];
        
        NSString* oratorName = logic.speechLog.oratorName;
        if (oratorName.length > 0) {
            NSDictionary* oratorNameAttributes = @{
                                                   NSFontAttributeName : [UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline],
                                                   NSForegroundColorAttributeName : params[@"defaultTextColor"],
                                                   };
            NSAttributedString* oratorNameString = [[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"\n%@",oratorName] attributes:oratorNameAttributes];
            [speechTypeString appendAttributedString:oratorNameString];
            _speechTypeSelectionButton.titleLabel.numberOfLines = 2;
        } else {
            _speechTypeSelectionButton.titleLabel.numberOfLines = 1;
        }
        [_speechTypeSelectionButton setAttributedTitle:speechTypeString forState:UIControlStateNormal];
    }
}


-(void) updateTimerLightsText:(NSNotification*) notification
{
    BSSpeechTimerLogic* timerLogic = self.speechTimerLogic;
    if (notification && notification.object != timerLogic) {
        return;
    }

    BSSpeechType* speechType = timerLogic.speechType;
    
    self.timerIndicatorGreenLabel.text = BSNotNilString(speechType.timeMarkGreenLabel);
    self.timerIndicatorYellowLabel.text = BSNotNilString(speechType.timeMarkYellowLabel);
    self.timerIndicatorRedLabel.text = BSNotNilString(speechType.timeMarkRedLabel);
    
    if (_timerProgressStopLabel) {
        _timerProgressStopLabel.text = BSNotNilString(timerLogic.speechType.timeMarkBlinkLabel);
    }
}


-(void) updateTimerDisplay:(NSNotification*) notification
{
    BSSpeechTimerLogic* timerLogic = self.speechTimerLogic;
    if (notification && notification.object != timerLogic) {
        return;
    }
    BSTimeIntervalView* timeIntervalView = _timeIntervalView;
    timeIntervalView.separatorDisplayed = timerLogic.showTimeSeparator;
    timeIntervalView.displayedTime = timerLogic.displayedTime;
    
    if (_timerProgressView) {
        float currentProgress = timerLogic.currentProgress;
        // don't animate because we're already changing it rapidly
        [_timerProgressView setProgress:currentProgress animated:NO];
    }
}


-(void) updateTimeMark:(NSNotification*) notification
{
    BSSpeechTimerLogic* timerLogic = self.speechTimerLogic;
    if (notification && notification.object != timerLogic) {
        return;
    }

    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    NSDictionary* userInfo = notification.userInfo;
    BSSpeechTimeMark lastTimeMark = [userInfo[BSSpeechTimerLogicPreviousTimeMarkKey] intValue];
    BSSpeechTimeMark currentTimeMark = [userInfo[BSSpeechTimerLogicCurrentTimeMarkKey] intValue];
    
    //CIFiltera
    [UIView animateWithDuration:[params[@"timeIndicatorColorChangeAnimationInterval"] doubleValue] animations:^{
        // update the background color of the layers and not the labels to make animations work.
        // http://stackoverflow.com/questions/3762561/how-to-animate-the-background-color-of-a-uilabel
        switch (lastTimeMark) {
            case BSSpeechTimeMarkGreen:
                self.timerIndicatorGreenLabel.layer.backgroundColor =  [params[@"timerIndicatorDarkGreenBackgroundColor"] CGColor];
                break;
            case BSSpeechTimeMarkYellow:
                self.timerIndicatorYellowLabel.layer.backgroundColor =  [params[@"timerIndicatorDarkYellowBackgroundColor"] CGColor];
                break;
            case BSSpeechTimeMarkRed:
                self.timerIndicatorRedLabel.layer.backgroundColor =  [params[@"timerIndicatorDarkRedBackgroundColor"] CGColor];
                break;
            case BSSpeechTimeMarkBlink:
                [self.blinkTimer  invalidate];
                self.blinkTimer = nil;
                break;
            default:
                break;
        }
        
        switch (currentTimeMark) {
            case BSSpeechTimeMarkGreen:
                self.timerIndicatorGreenLabel.layer.backgroundColor =  [params[@"timerIndicatorGreenBackgroundColor"] CGColor];
                break;
            case BSSpeechTimeMarkYellow:
                self.timerIndicatorYellowLabel.layer.backgroundColor =  [params[@"timerIndicatorYellowBackgroundColor"] CGColor];
                break;
                
            case BSSpeechTimeMarkRed:
                self.timerIndicatorRedLabel.layer.backgroundColor =  [params[@"timerIndicatorRedBackgroundColor"] CGColor];
                break;
            case BSSpeechTimeMarkBlink: {
                NSTimer* blinkTimer = [NSTimer scheduledTimerWithTimeInterval:[params[@"timeIndicatorBlinkInterval"] doubleValue]/2 target:self selector:@selector(blinkFromTimer:) userInfo:nil repeats:YES];
                if ([blinkTimer respondsToSelector:@selector(setTolerance:)]) {
                    [blinkTimer setTolerance:[params[@"timerIndicatorRefreshInterval"] doubleValue]];
                }
                [self.blinkTimer invalidate];
                self.blinkTimer = blinkTimer;
            }
                break;
            case BSSpeechTimeMarkNone:
            case BSSpeechTimeMarkStarted:
                // reset
                self.timerIndicatorGreenLabel.layer.backgroundColor =  [params[@"timerIndicatorDarkGreenBackgroundColor"] CGColor];
                self.timerIndicatorYellowLabel.layer.backgroundColor =  [params[@"timerIndicatorDarkYellowBackgroundColor"] CGColor];
                self.timerIndicatorRedLabel.layer.backgroundColor =  [params[@"timerIndicatorDarkRedBackgroundColor"] CGColor];
                break;
            default:
                break;
        }
    } completion:nil];
    
}


/*
-(void) updateSpeechTypeText:(NSNotification*) notification
{
    NSDictionary* userInfo = notification.userInfo;
    NSString* speechTypeText = userInfo[BSSpeechTimerLogicSpeechTypeTextKey];
    if (speechTypeText) {
        [self.speechTypeSelectionButton setTitle:speechTypeText forState:UIControlStateNormal];
    }
}
 */

-(void) documentAvailable:(NSNotification*) notification
{
    // The managed object context may not be available when state restoration is going on, thus we rely on this method to check it.
    BSSpeechTimerDataController* ctrl = notification.object;
    self.speechTimerLogic = ctrl.speechTimerLogic;
}

#pragma mark Timer Handlers

-(void) blinkFromTimer:(NSTimer*) timer
{
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];

    [UIView animateWithDuration:[params[@"timeIndicatorBlinkInterval"] doubleValue]/2 animations:^{
        if (self.blinkActive) {
            self.timerIndicatorGreenLabel.layer.backgroundColor =  [params[@"timerIndicatorGreenBackgroundColor"] CGColor];
            self.timerIndicatorYellowLabel.layer.backgroundColor =  [params[@"timerIndicatorYellowBackgroundColor"] CGColor];
            self.timerIndicatorRedLabel.layer.backgroundColor =  [params[@"timerIndicatorRedBackgroundColor"] CGColor];
        } else {
            // make it dark
            self.timerIndicatorGreenLabel.layer.backgroundColor =  [params[@"timerIndicatorDarkGreenBackgroundColor"] CGColor];
            self.timerIndicatorYellowLabel.layer.backgroundColor =  [params[@"timerIndicatorDarkYellowBackgroundColor"] CGColor];
            self.timerIndicatorRedLabel.layer.backgroundColor =  [params[@"timerIndicatorDarkRedBackgroundColor"] CGColor];
        }
    } completion:^(BOOL finished) {
        self.blinkActive = !self.blinkActive;
    }];
}

#pragma mark UIViewController


- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

-(void)loadView
{
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];

    // creation
    UIView* view = [UIView new];
    view.backgroundColor = params[@"defaultBackgroundColor"];

    //UILabel* timerNumericDisplayLabel = [UILabel new];
    
    [view addSubview:self.timerIndicatorGreenLabel];
    [view addSubview:self.timerIndicatorYellowLabel];
    [view addSubview:self.timerIndicatorRedLabel];
    [view addSubview:self.timeIntervalView];

    // The TV-Out view controller doesn't have these buttons.

    self.view = view;
}


- (void)viewDidLoad
{
    [super viewDidLoad];
	// Do any additional setup after loading the view.
    
    CFBundleRef mainBundle = CFBundleGetMainBundle ();
    
    OSStatus result;
	result = AudioServicesCreateSystemSoundID(CFBundleCopyResourceURL(mainBundle,CFSTR ("doorbell"),
                                                                      CFSTR ("aif"),
                                                                      NULL
                                                                      ), &_warningSoundID);
	if (result != kAudioServicesNoError) {
        BSDebugLog(@"Could not register warning sound: %ld",result);
	}
    
	result = AudioServicesCreateSystemSoundID(CFBundleCopyResourceURL(mainBundle,CFSTR ("alarm"),
																	  CFSTR ("aif"),
																	  NULL
																	  ), &_alarmSoundID);
	if (result != kAudioServicesNoError) {
        BSDebugLog(@"Could not register alarm sound: %ld",result);
	}
    
    BSSpeechTimerLogic* timerLogic = self.speechTimerLogic;
    
    NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
    [nc addObserver:self
           selector:@selector(documentAvailable:) name:BSSpeechTimerDataAvailableNotification object:nil];
    //[nc addObserver:self selector:@selector(updateSpeechTypeText:) name:BSSpeechTimerLogicUpdateSpeechTypeTextNotification object:timerLogic];
    [nc addObserver:self selector:@selector(updateButtonTexts:) name:BSSpeechTimerLogicUpdateButtonTextsNotification object:nil];
    [nc addObserver:self selector:@selector(updateTimerLightsText:) name:BSSpeechTimerLogicUpdateTimerLightsTextNotification object:nil];
    [nc addObserver:self selector:@selector(updateTimerDisplay:) name:BSSpeechTimerLogicUpdateTimerDisplayNotification object:nil];
    [nc addObserver:self selector:@selector(updateTimeMark:) name:BSSpeechTimerLogicUpdateTimeMarkNotification object:nil];
    
    // During restoration, the managed object context is usually nil at this point, so we can't use the data objects
    BSDebugLog(@"ManagedObjectContext: %@",self.speechTimerLogic.managedObjectContext);
}


- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

-(void)encodeRestorableStateWithCoder:(NSCoder *)coder
{
    [super encodeRestorableStateWithCoder:coder];
    
    if (_timerIndicatorGreenLabel) {
        [coder encodeObject:_timerIndicatorGreenLabel.text forKey:@"timerIndicatorGreenLabelText"];
    }
    if (_timerIndicatorYellowLabel) {
        [coder encodeObject:_timerIndicatorYellowLabel.text forKey:@"timerIndicatorYellowLabelText"];
    }
    if (_timerIndicatorRedLabel) {
        [coder encodeObject:_timerIndicatorRedLabel.text forKey:@"timerIndicatorRedLabelText"];
    }
    if (_timeIntervalView) {
        [coder encodeDouble:_timeIntervalView.displayedTime forKey:@"timeIntervalViewDisplayedTime"];
        [coder encodeBool:_timeIntervalView.separatorDisplayed forKey:@"timeIntervalViewSeparatorDisplayed"];
    }
    if (_startButton) {
        [coder encodeButtonTitle:_startButton forKey:@"startButtonTitle"];
    }
    if (_stopButton) {
        [coder encodeButtonTitle:_stopButton  forKey:@"stopButtonTitle"];
    }
    if (_timerProgressView) {
        [coder encodeFloat:_timerProgressView.progress forKey:@"timerProgressViewProgress"];
    }
    if (_timerProgressStopLabel) {
        [coder encodeObject:_timerProgressStopLabel.text forKey:@"timerProgressStopLabelText"];
    }
    
    [coder encodeButtonTitle:_speechTypeSelectionButton forKey:@"speechTypeSelectionButtonTitle"];
    
    if (self.blinkTimer) {
        [coder encodeBool:YES forKey:@"blinkTimerActive"];
    }
    [coder encodeObject:self.timerIndicatorGreenLabel.backgroundColor forKey:@"timerIndicatorGreenBackgroundColor"];
    [coder encodeObject:self.timerIndicatorYellowLabel.backgroundColor forKey:@"timerIndicatorYellowBackgroundColor"];
    [coder encodeObject:self.timerIndicatorRedLabel.backgroundColor forKey:@"timerIndicatorRedBackgroundColor"];
}


-(void)decodeRestorableStateWithCoder:(NSCoder *)coder
{
    [super decodeRestorableStateWithCoder:coder];
    if (_timerIndicatorGreenLabel) {
        _timerIndicatorGreenLabel.text = [coder decodeObjectForKey:@"timerIndicatorGreenLabelText"];
    }
    if (_timerIndicatorYellowLabel) {
        _timerIndicatorYellowLabel.text = [coder decodeObjectForKey:@"timerIndicatorYellowLabelText"];
    }
    if (_timerIndicatorRedLabel) {
        _timerIndicatorRedLabel.text = [coder decodeObjectForKey:@"timerIndicatorRedLabelText"];
    }
    if (_timeIntervalView) {
        _timeIntervalView.displayedTime = [coder decodeDoubleForKey:@"timeIntervalViewDisplayedTime"];
        _timeIntervalView.separatorDisplayed = [coder decodeBoolForKey:@"timeIntervalViewSeparatorDisplayed"];
    }
    if (_startButton) {
        [coder decodeButtonTitle:_startButton forKey:@"startButtonTitle"];
    }
    if (_stopButton) {
        [coder decodeButtonTitle:_stopButton forKey:@"stopButtonTitle"];
    }
    if (_timerProgressView) {
        _timerProgressView.progress = [coder decodeFloatForKey:@"timerProgressViewProgress"];
    }
    if (_timerProgressStopLabel) {
        _timerProgressStopLabel.text = [coder decodeObjectForKey:@"timerProgressStopLabelText"];
    }
    [coder decodeButtonTitle:_speechTypeSelectionButton forKey:@"speechTypeSelectionButtonTitle"];
    
    if ([coder decodeBoolForKey:@"blinkTimerActive"]) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        self.blinkTimer = [NSTimer scheduledTimerWithTimeInterval:[params[@"timeIndicatorBlinkInterval"] doubleValue] target:self selector:@selector(blinkFromTimer:) userInfo:nil repeats:YES];
    }
    self.timerIndicatorGreenLabel.backgroundColor = [coder decodeObjectForKey:@"timerIndicatorGreenBackgroundColor"];
    self.timerIndicatorYellowLabel.backgroundColor = [coder decodeObjectForKey:@"timerIndicatorYellowBackgroundColor"];
    self.timerIndicatorRedLabel.backgroundColor = [coder decodeObjectForKey:@"timerIndicatorRedBackgroundColor"];
}

-(void)applicationFinishedRestoringState
{
    [super applicationFinishedRestoringState];
    BSDebugLog(@"Managed Object Context: %@",self.speechTimerLogic.managedObjectContext);
}

#pragma mark NSObject

+(instancetype) new
{
    BSSpeechTimerViewControllerIOS* ctrl = [[self alloc] init];
    //ctrl.speechTimerLogic = [BSSpeechTimerLogic defaultInstance];
    //ctrl.restorationClass = self;
    //ctrl.restorationIdentifier = NSStringFromClass(self);
    return ctrl;
}

-(void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [self.blinkTimer invalidate];
    if (_alarmSoundID) {
        AudioServicesDisposeSystemSoundID(_alarmSoundID);
    }
    if (_warningSoundID) {
        AudioServicesDisposeSystemSoundID(_warningSoundID);
    }
}

#pragma mark Property Access

-(UIFont*) buttonFont
{
    return [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];
}

-(UIFont*) timerControlFont
{
    if (!_timerControlFont) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        _timerControlFont = [self.buttonFont fontWithSize:[params[@"timerControlFontHeight"] floatValue]];
    }
    return _timerControlFont;
}

-(UIProgressView *)timerProgressView
{
    if (!_timerProgressView) {
        _timerProgressView = [[UIProgressView alloc] initWithProgressViewStyle:UIProgressViewStyleDefault];
    }
    return _timerProgressView;
}


-(BSTimeIntervalView *)timeIntervalView
{
    if (!_timeIntervalView) {
        _timeIntervalView = [BSTimeIntervalView new];
        _timeIntervalView.timeSeparator = [NSLocale timeComponentSeparator];
        _timeIntervalView.displayFont = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        _timeIntervalView.backgroundColor = params[@"defaultBackgroundColor"];
        _timeIntervalView.textColor = params[@"defaultTextColor"];
    }
    return _timeIntervalView;
}


-(UIButton *)startButton
{
    if (!_startButton) {
        BSSpeechTimerLogic* timerLogic = self.speechTimerLogic;
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];

        _startButton = [UIButton buttonWithType:UIButtonTypeSystem];
        _startButton.backgroundColor = params[@"startButtonBackgroundColor"];
        [_startButton setTitleColor:params[@"startButtonTextColor"] forState:UIControlStateNormal];
        //[_startButton setTitle:timerLogic.greenButtonText forState:UIControlStateNormal];
        [self button:_startButton setSpeechTimerControlState:timerLogic.greenButtonState];

        [_startButton addTarget:self action:@selector(greenButtonPressed:) forControlEvents:UIControlEventTouchUpInside];
        _startButton.titleLabel.font = self.timerControlFont;
    }
    return _startButton;
}


-(UIButton *)stopButton
{
    if (!_stopButton) {
        BSSpeechTimerLogic* timerLogic = self.speechTimerLogic;
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];

        _stopButton = [UIButton buttonWithType:UIButtonTypeSystem];
        _stopButton.backgroundColor = params[@"stopButtonBackgroundColor"];
        [_stopButton setTitleColor:params[@"stopButtonTextColor"] forState:UIControlStateNormal];
        [self button:_stopButton setSpeechTimerControlState:timerLogic.redButtonState];

        [_stopButton addTarget:self action:@selector(redButtonPressed:) forControlEvents:UIControlEventTouchUpInside];
        _stopButton.titleLabel.font = self.timerControlFont;
    }
    return _stopButton;
}

-(UILabel *)timerProgressStopLabel
{
    if (!_timerProgressStopLabel) {
        _timerProgressStopLabel = [UILabel new];
        _timerProgressStopLabel.adjustsFontSizeToFitWidth = YES;
        _timerProgressStopLabel.numberOfLines = 1;
        _timerProgressStopLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleCaption1];
    }
    return _timerProgressStopLabel;
}


-(UILabel*) timerIndicatorGreenLabel
{
    if (!_timerIndicatorGreenLabel) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        
        _timerIndicatorGreenLabel = [self newTimerIndicatorLabel];
        _timerIndicatorGreenLabel.layer.backgroundColor = [params[@"timerIndicatorDarkGreenBackgroundColor"] CGColor];
        _timerIndicatorGreenLabel.textColor = params[@"timerIndicatorGreenTextColor"];
    }
    return _timerIndicatorGreenLabel;
}


-(UILabel *)timerIndicatorYellowLabel
{
    if (!_timerIndicatorYellowLabel) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];

        _timerIndicatorYellowLabel = [self newTimerIndicatorLabel];
        _timerIndicatorYellowLabel.layer.backgroundColor = [params[@"timerIndicatorDarkYellowBackgroundColor"] CGColor];
        _timerIndicatorYellowLabel.textColor = params[@"timerIndicatorYellowTextColor"];
    }
    return _timerIndicatorYellowLabel;
}


-(UILabel *)timerIndicatorRedLabel
{
    if (!_timerIndicatorRedLabel) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];

        _timerIndicatorRedLabel = [self newTimerIndicatorLabel];
        _timerIndicatorRedLabel.layer.backgroundColor = [params[@"timerIndicatorDarkRedBackgroundColor"] CGColor];
        _timerIndicatorRedLabel.textColor = params[@"timerIndicatorRedTextColor"];
    }
    return _timerIndicatorRedLabel;
}


-(UIButton *)speechTypeSelectionButton
{
    if (!_speechTypeSelectionButton) {

        _speechTypeSelectionButton = [self newButton];
        // TODO: add orator name and load from the memento.
        [_speechTypeSelectionButton setTitle:NSLocalizedString(@"Speech Type",@"Speech type button label") forState:UIControlStateNormal];
        [_speechTypeSelectionButton addTarget:self action:@selector(selectSpeechType:) forControlEvents:UIControlEventTouchUpInside];

    }
    return _speechTypeSelectionButton;
}


-(UIButton *)flagTriggerButton
{
    if (!_flagTriggerButton) {
        _flagTriggerButton = [self newButton];
        [_flagTriggerButton setTitle:NSLocalizedString(@"Flag", @"Timer Button") forState:UIControlStateNormal];
        // TODO: add action / target.

    }
    return _flagTriggerButton;
}


#pragma mark Action Handlers

-(void) selectSpeechType:(id) sender
{
    BSSpeechTypeSelectionViewControllerIOS* selectionCtrl = [self newSpeechTypeSelectionViewController];
    UINavigationController* navCtrl = [[UINavigationController alloc] initWithRootViewController:selectionCtrl];
    selectionCtrl.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(selectSpeechTypeDone:)];
    navCtrl.restorationIdentifier = BSSpeechTypeSelectionNavigationControllerRestorationID;
    
    [self presentViewController:navCtrl animated:YES completion:^{
        self.speechTypeSelectionViewController = selectionCtrl;
    }];
}


-(void) greenButtonPressed:(id) sender
{
    if (![self.speechTimerLogic greenButtonPressed:sender]) {
        [self selectSpeechType:sender];
    }
}


-(void) redButtonPressed:(id) sender
{
    if (![self.speechTimerLogic redButtonPressed:sender]) {
        [self selectSpeechType:sender];
    }
}

-(void) selectSpeechTypeDone:(id) sender
{
    BSDebugLog(@"sender: %@",sender);
    // TODO: get data from speechTypeSelectionViewController
    [self dismissViewControllerAnimated:YES completion:^{
        [self updateSpeechTypeSelection];
    }];
}



#pragma mark UIAccelerometerDelegate

-(void)accelerometer:(UIAccelerometer *)accelerometer didAccelerate:(UIAcceleration *)acceleration
{
    const float threshold = 0.9f;
	if(fabsf(acceleration.y) > threshold) {
        // TODO: display flag?
    }
}

#pragma mark UIViewControllerRestoration

@end
