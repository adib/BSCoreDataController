//
//  BSSpeechTimerViewControllerIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 29-06-13.
//
//

#import <AudioToolbox/AudioToolbox.h>

#import "BSSpeechTimerLogic.h"
#import "BSSpeechTimerMemento.h"
#import "BSTimeIntervalView.h"
#import "FoundationAdditions.h"
#import "UIKitAdditions.h"
#import "BSHumanInterfaceParameter.h"
#import "BSSpeechTimerViewControllerIOS.h"
#import "BSSpeechTypeSelectionViewControllerIOS.h"
#import "BSSpeechLog.h"
#import "BSSpeechType.h"

NSString* const BSSpeechTypeSelectionNavigationControllerRestorationID = @"BSSpeechTypeSelectionNavigationControllerRestorationID";

@interface BSSpeechTimerViewControllerIOS ()<UIAccelerometerDelegate,UIViewControllerRestoration>

@property (nonatomic,strong) UIFont* timerControlFont;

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

#pragma mark Factories

-(BSSpeechTypeSelectionViewControllerIOS*) newSpeechTypeSelectionViewController
{
    BSSpeechTimerLogic* timerLogic = [BSSpeechTimerLogic defaultInstance];
    BSSpeechTypeSelectionViewControllerIOS* selectionCtrl = [BSSpeechTypeSelectionViewControllerIOS new];
    selectionCtrl.managedObjectContext = timerLogic.managedObjectContext;
    selectionCtrl.title = NSLocalizedString(@"Select Speech Type", @"Control Title");
    selectionCtrl.selectedSpeechType = timerLogic.selectedSpeechType;
    return selectionCtrl;
}



#pragma mark Notification Handlers

-(void) updateButtonTexts:(NSNotification*) notification
{
    //BSSpeechTimerLogicUpdateButtonTextsNotification
    NSDictionary* userInfo = notification.userInfo;
    BSSpeechTimerLogic* logic = notification.object;
    [self.startButton setTitle:logic.memento.greenButtonText forState:UIControlStateNormal];
    [self.stopButton setTitle:logic.memento.redButtonText forState:UIControlStateNormal];
    
    NSString* speechTypeText = userInfo[BSSpeechTimerLogicSpeechTypeTextKey];
    if (speechTypeText) {
        [self.speechTypeSelectionButton setTitle:speechTypeText forState:UIControlStateNormal];
    }
    
    NSString* oratorNameText = userInfo[BSSpeechTimerLogicOratorNameTextKey];
    if (oratorNameText) {
        // TODO: update orator name
    }
}


-(void) updateTimerLightsText:(NSNotification*) notification
{
    BSSpeechTimerLogic* timerLogic = notification.object;
    
    NSDictionary* userInfo = notification.userInfo;
    NSString* greenText = userInfo[BSSpeechTimerLogicGreenLightTextKey];
    if (greenText) {
        self.timerIndicatorGreenLabel.text = greenText;
    }
    NSString* yellowText = userInfo[BSSpeechTimerLogicYellowLightTextKey];
    if (yellowText) {
        self.timerIndicatorYellowLabel.text = yellowText;
    }
    NSString* redText = userInfo[BSSpeechTimerLogicRedLightTextKey];
    if (redText) {
        self.timerIndicatorRedLabel.text = redText;
    }
    
    if (_timerProgressStopLabel) {
        _timerProgressStopLabel.text = BSNotNilString(timerLogic.memento.speechType.timeMarkBlinkLabel);
    }
}


-(void) updateTimerDisplay:(NSNotification*) notification
{
    BSSpeechTimerLogic* timerLogic = notification.object;
    BSTimeIntervalView* timeIntervalView = _timeIntervalView;
    timeIntervalView.separatorDisplayed = timerLogic.memento.showTimeSeparator;
    timeIntervalView.displayedTime = timerLogic.memento.displayedTime;
    
    _timerProgressView.progress  = timerLogic.memento.currentProgress;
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
    BSSpeechTimerLogic* timerLogic = [BSSpeechTimerLogic defaultInstance];
    BSHumanInterfaceParameter* params = [BSHumanInterfaceParameter defaultInstance];

    // creation
    UIView* view = [UIView new];
    UILabel* timerIndicatorGreenLabel = [UILabel new];
    UILabel* timerIndicatorYellowLabel = [UILabel new];
    UILabel* timerIndicatorRedLabel = [UILabel new];
    //UILabel* timerNumericDisplayLabel = [UILabel new];
    UIProgressView* timerProgressView = self.timerProgressView;
    UIButton* speechTypeSelectionButton = [UIButton buttonWithType:UIButtonTypeSystem];
    UIButton* flagTriggerButton = [UIButton buttonWithType:UIButtonTypeSystem];

    UIColor* defaultTextColor = params[@"defaultTextColor"];
    UIColor* defaultButtonBackgroundColor = params[@"defaultButtonBackgroundColor"];

    timerIndicatorGreenLabel.backgroundColor = params[@"timerIndicatorGreenBackgroundColor"];
    timerIndicatorYellowLabel.backgroundColor = params[@"timerIndicatorYellowBackgroundColor"];
    timerIndicatorRedLabel.backgroundColor = params[@"timerIndicatorRedBackgroundColor"];
    timerIndicatorGreenLabel.textColor = params[@"timerIndicatorGreenTextColor"];
    timerIndicatorYellowLabel.textColor = params[@"timerIndicatorYellowTextColor"];
    timerIndicatorRedLabel.textColor = params[@"timerIndicatorRedTextColor"];
    
    speechTypeSelectionButton.backgroundColor = defaultButtonBackgroundColor;
    flagTriggerButton.backgroundColor = defaultButtonBackgroundColor;
    
    //[speechTypeSelectionButton setTitleColor:defaultTextColor forState:UIControlStateNormal];
    [flagTriggerButton setTitleColor:defaultTextColor forState:UIControlStateNormal];
    
    
    
    [speechTypeSelectionButton setTitle:NSLocalizedString(@"Speech Type",@"Speech type button label") forState:UIControlStateNormal];
    [speechTypeSelectionButton addTarget:self action:@selector(selectSpeechType:) forControlEvents:UIControlEventTouchUpInside];
    
    [flagTriggerButton setTitle:NSLocalizedString(@"Flag", @"Timer Button") forState:UIControlStateNormal];
    
    
    CGFloat timerIndicatorRoundedRectRadius = [params[@"timerIndicatorRoundedRectRadius"] floatValue];
    timerIndicatorGreenLabel.layer.cornerRadius = timerIndicatorRoundedRectRadius;
    timerIndicatorYellowLabel.layer.cornerRadius = timerIndicatorRoundedRectRadius;
    timerIndicatorRedLabel.layer.cornerRadius = timerIndicatorRoundedRectRadius;
    
    timerIndicatorGreenLabel.textAlignment = NSTextAlignmentCenter;
    timerIndicatorYellowLabel.textAlignment = NSTextAlignmentCenter;
    timerIndicatorRedLabel.textAlignment = NSTextAlignmentCenter;
    
    timerIndicatorGreenLabel.numberOfLines = 1;
    timerIndicatorYellowLabel.numberOfLines = 1;
    timerIndicatorRedLabel.numberOfLines = 1;
    
    timerIndicatorGreenLabel.adjustsFontSizeToFitWidth = YES;
    timerIndicatorYellowLabel.adjustsFontSizeToFitWidth = YES;
    timerIndicatorRedLabel.adjustsFontSizeToFitWidth = YES;
    
    UIFont* timerIndicatorFont = [[UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline] fontWithSize:[params[@"timerIndicatorFontHeight"] floatValue]];
    timerIndicatorGreenLabel.font = timerIndicatorFont;
    timerIndicatorYellowLabel.font = timerIndicatorFont;
    timerIndicatorRedLabel.font = timerIndicatorFont;
    
    
    //timerControlFontHeight
    
    UIFont* buttonFont = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];
    speechTypeSelectionButton.titleLabel.font = buttonFont;

    UIFont* timerControlFont = [buttonFont fontWithSize:[params[@"timerControlFontHeight"] floatValue]];

    
    timerIndicatorGreenLabel.text = @"1:00";
    timerIndicatorYellowLabel.text = @"2:00";
    timerIndicatorRedLabel.text = @"3:00";
    //timerProgressStopLabel.text = @"3:30";
    
    [view addSubview:timerIndicatorGreenLabel];
    [view addSubview:timerIndicatorYellowLabel];
    [view addSubview:timerIndicatorRedLabel];
    [view addSubview:self.timeIntervalView];
    [view addSubview:timerProgressView];
    [view addSubview:self.timerProgressStopLabel];
    [view addSubview:speechTypeSelectionButton];
    [view addSubview:self.startButton];
    [view addSubview:self.stopButton];
    [view addSubview:flagTriggerButton];
    
    self.view = view;
    self.timerIndicatorGreenLabel = timerIndicatorGreenLabel;
    self.timerIndicatorYellowLabel = timerIndicatorYellowLabel;
    self.timerIndicatorRedLabel = timerIndicatorRedLabel;
    self.timerProgressView = timerProgressView;
    self.speechTypeSelectionButton = speechTypeSelectionButton;
    self.flagTriggerButton = flagTriggerButton;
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
    
    BSSpeechTimerLogic* timerLogic = [BSSpeechTimerLogic defaultInstance];
    
    NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
    [nc addObserver:self selector:@selector(updateButtonTexts:) name:BSSpeechTimerLogicUpdateButtonTextsNotification object:timerLogic];
    [nc addObserver:self selector:@selector(updateTimerLightsText:) name:BSSpeechTimerLogicUpdateTimerLightsTextNotification object:timerLogic];
    [nc addObserver:self selector:@selector(updateTimerDisplay:) name:BSSpeechTimerLogicUpdateTimerDisplayNotification object:timerLogic];
    //[nc addObserver:self selector:@selector(updateSpeechTypeText:) name:BSSpeechTimerLogicUpdateSpeechTypeTextNotification object:timerLogic];
}


- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

-(void)encodeRestorableStateWithCoder:(NSCoder *)coder
{
    [super encodeRestorableStateWithCoder:coder];
    /*
    if (_timerIndicatorGreenLabel) {
        [coder encodeObject:_timerIndicatorGreenLabel.text forKey:@"timerIndicatorGreenLabelText"];
    }
    if (_timerIndicatorYellowLabel) {
        [coder encodeObject:_timerIndicatorGreenLabel.text forKey:@"timerIndicatorYellowLabelText"];
    }
    if (_timerIndicatorRedLabel) {
        [coder encodeObject:_timerIndicatorGreenLabel.text forKey:@"timerIndicatorRedLabelText"];
    }
    if (_timeIntervalView) {
        [coder encodeDouble:_timeIntervalView.displayedTime forKey:@"timeIntervalViewDisplayedTime"];
        [coder encodeBool:_timeIntervalView.separatorDisplayed forKey:@"timeIntervalViewSeparatorDisplayed"];
    }
    if (_startButton) {
        [coder encodeObject:_startButton.titleLabel.text forKey:@"startButtonTitle"];
    }
    if (_stopButton) {
        [coder encodeObject:_stopButton.titleLabel.text forKey:@"stopButtonTitle"];
    }
    if (_timerProgressView) {
        [coder encodeFloat:_timerProgressView.progress forKey:@"timerProgressViewProgress"];
    }
    if (_timerProgressStopLabel) {
        [coder encodeObject:_timerProgressStopLabel.text forKey:@"timerProgressStopLabelText"];
    }
     */
}

-(void)decodeRestorableStateWithCoder:(NSCoder *)coder
{
    [super decodeRestorableStateWithCoder:coder];
}

#pragma mark NSObject

+(instancetype) new
{
    BSSpeechTimerViewControllerIOS* ctrl = [[self alloc] init];
    ctrl.restorationClass = self;
    ctrl.restorationIdentifier = NSStringFromClass(self);
    return ctrl;
}

-(void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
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
        BSHumanInterfaceParameter* params = [BSHumanInterfaceParameter defaultInstance];
        _timerControlFont = [self.buttonFont fontWithSize:[params[@"timerControlFontHeight"] floatValue]];
    }
    return _timerControlFont;
}

-(UIProgressView *)timerProgressView
{
    if (!_timerProgressView) {
        _timerProgressView = [[UIProgressView alloc] initWithProgressViewStyle:UIProgressViewStyleDefault];
        _timerProgressView.progress = [BSSpeechTimerLogic defaultInstance].memento.currentProgress;
    }
    return _timerProgressView;
}


-(BSTimeIntervalView *)timeIntervalView
{
    if (!_timeIntervalView) {
        BSSpeechTimerLogic* timerLogic = [BSSpeechTimerLogic defaultInstance];
        _timeIntervalView = [BSTimeIntervalView new];
        _timeIntervalView.timeSeparator = [BSSpeechTimerModel timeComponentSeparator];
        _timeIntervalView.displayFont = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];
        BSHumanInterfaceParameter* params = [BSHumanInterfaceParameter defaultInstance];
        _timeIntervalView.backgroundColor = params[@"defaultBackgroundColor"];
        _timeIntervalView.textColor = params[@"defaultTextColor"];
        _timeIntervalView.displayedTime = timerLogic.memento.displayedTime;
        _timeIntervalView.separatorDisplayed = timerLogic.memento.showTimeSeparator;
    }
    return _timeIntervalView;
}


-(UIButton *)startButton
{
    if (!_startButton) {
        BSSpeechTimerLogic* timerLogic = [BSSpeechTimerLogic defaultInstance];
        BSHumanInterfaceParameter* params = [BSHumanInterfaceParameter defaultInstance];

        _startButton = [UIButton buttonWithType:UIButtonTypeSystem];
        _startButton.backgroundColor = params[@"startButtonBackgroundColor"];
        [_startButton setTitleColor:params[@"startButtonTextColor"] forState:UIControlStateNormal];
        [_startButton setTitle:timerLogic.memento.greenButtonText forState:UIControlStateNormal];
        [_startButton addTarget:self action:@selector(greenButtonPressed:) forControlEvents:UIControlEventTouchUpInside];
        _startButton.titleLabel.font = self.timerControlFont;
    }
    return _startButton;
}

-(UIButton *)stopButton
{
    if (!_stopButton) {
        BSSpeechTimerLogic* timerLogic = [BSSpeechTimerLogic defaultInstance];
        BSHumanInterfaceParameter* params = [BSHumanInterfaceParameter defaultInstance];

        _stopButton = [UIButton buttonWithType:UIButtonTypeSystem];
        _stopButton.backgroundColor = params[@"stopButtonBackgroundColor"];
        [_stopButton setTitleColor:params[@"stopButtonTextColor"] forState:UIControlStateNormal];
        [_stopButton setTitle:timerLogic.memento.redButtonText forState:UIControlStateNormal];
        [_stopButton addTarget:self action:@selector(redButtonPressed:) forControlEvents:UIControlEventTouchUpInside];
        _stopButton.titleLabel.font = self.timerControlFont;
    }
    return _stopButton;
}

-(UILabel *)timerProgressStopLabel
{
    if (!_timerProgressStopLabel) {
        BSSpeechTimerLogic* timerLogic = [BSSpeechTimerLogic defaultInstance];
        BSHumanInterfaceParameter* params = [BSHumanInterfaceParameter defaultInstance];

        _timerProgressStopLabel = [UILabel new];
        _timerProgressStopLabel.adjustsFontSizeToFitWidth = YES;
        _timerProgressStopLabel.numberOfLines = 1;
        _timerProgressStopLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleCaption1];
        _timerProgressStopLabel.text = BSNotNilString(timerLogic.memento.speechType.timeMarkBlinkLabel);

    }
    return _timerProgressStopLabel;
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
    if (![[BSSpeechTimerLogic defaultInstance] greenButtonPressed:sender]) {
        [self selectSpeechType:sender];
    }
}


-(void) redButtonPressed:(id) sender
{
    if (![[BSSpeechTimerLogic defaultInstance] redButtonPressed:sender]) {
        [self selectSpeechType:sender];
    }
}

-(void) selectSpeechTypeDone:(id) sender
{
    BSSpeechTimerLogic* timerLogic = [BSSpeechTimerLogic defaultInstance];

    BSDebugLog(@"sender: %@",sender);
    // TODO: get data from speechTypeSelectionViewController
    [self dismissViewControllerAnimated:YES completion:^{
        BSSpeechType* selectedSpeechType = self.speechTypeSelectionViewController.selectedSpeechType;
        if (selectedSpeechType) {
            [timerLogic selectSpeechType:selectedSpeechType];
        }
        self.speechTypeSelectionViewController = nil;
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

+ (UIViewController *) viewControllerWithRestorationIdentifierPath:(NSArray *)identifierComponents coder:(NSCoder *)coder
{
    NSString* identifier = [identifierComponents lastObject];
    Class cls = NSClassFromString(identifier);
    if (cls) {
        return [cls new];
    }
    return nil;
}

@end
