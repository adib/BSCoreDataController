//
//  BSSpeechTimerViewControllerIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 29-06-13.
//
//

#import <AudioToolbox/AudioToolbox.h>
#import "BSSpeechTimerLogic.h"
#import "BSTimeIntervalView.h"
#import "FoundationAdditions.h"
#import "UIKitAdditions.h"
#import "BSHumanInterfaceParameter.h"
#import "BSSpeechTimerViewControllerIOS.h"
#import "BSSpeechTypeSelectionViewControllerIOS.h"
#import "BSSpeechLog.h"

NSString* const BSSpeechTypeSelectionNavigationControllerRestorationID = @"BSSpeechTypeSelectionNavigationControllerRestorationID";

@interface BSSpeechTimerViewControllerIOS ()<UIAccelerometerDelegate,UIViewControllerRestoration>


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
    NSString* greenButtonText = userInfo[BSSpeechTimerLogicGreenButtonTextKey];
    if (greenButtonText) {
        [self.startButton setTitle:greenButtonText forState:UIControlStateNormal];
    }
    NSString* redButtonText = userInfo[BSSpeechTimerLogicRedButtonTextKey];
    if (redButtonText) {
        [self.stopButton setTitle:redButtonText forState:UIControlStateNormal];
    }
    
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
}


-(void) updateTimerDisplay:(NSNotification*) notification
{
    NSDictionary* userInfo = notification.userInfo;
    BSTimeIntervalView* timeIntervalView = self.timeIntervalView;
    NSNumber* showTimeSeparator = userInfo[BSSpeechTimerLogicShowTimeSeparatorKey];
    if (showTimeSeparator) {
        timeIntervalView.separatorDisplayed = [showTimeSeparator boolValue];
    }
    NSNumber* curTime = userInfo[BSSpeechTimerLogicDisplayTimeKey];
    if (curTime) {
        timeIntervalView.displayedTime = [curTime doubleValue];
    }
    
    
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
    UILabel* timerProgressStopLabel = [UILabel new];
    UIButton* speechTypeSelectionButton = [UIButton buttonWithType:UIButtonTypeSystem];
    UIButton* startButton = [UIButton buttonWithType:UIButtonTypeSystem];
    UIButton* stopButton = [UIButton buttonWithType:UIButtonTypeSystem];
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
    
    [speechTypeSelectionButton setTitleColor:defaultTextColor forState:UIControlStateNormal];
    [flagTriggerButton setTitleColor:defaultTextColor forState:UIControlStateNormal];
    
    startButton.backgroundColor = params[@"startButtonBackgroundColor"];
    stopButton.backgroundColor = params[@"stopButtonBackgroundColor"];
    
    [startButton setTitleColor:params[@"startButtonTextColor"] forState:UIControlStateNormal];
    [stopButton setTitleColor:params[@"stopButtonTextColor"] forState:UIControlStateNormal];
    
    
    [startButton setTitle:NSLocalizedString(@"Start",@"Start button label") forState:UIControlStateNormal];
    [stopButton setTitle:NSLocalizedString(@"Reset",@"Reset button label") forState:UIControlStateNormal];
    
    [startButton addTarget:self action:@selector(greenButtonPressed:) forControlEvents:UIControlEventTouchUpInside];
    [stopButton addTarget:self action:@selector(redButtonPressed:) forControlEvents:UIControlEventTouchUpInside];
    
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
    
    timerProgressStopLabel.adjustsFontSizeToFitWidth = YES;
    timerProgressStopLabel.numberOfLines = 1;
    //timerProgressStopLabel.adjustsLetterSpacingToFitWidth = YES;
    timerProgressStopLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleCaption1];
    
    //timerControlFontHeight
    
    UIFont* buttonFont = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];
    speechTypeSelectionButton.titleLabel.font = buttonFont;

    UIFont* timerControlFont = [buttonFont fontWithSize:[params[@"timerControlFontHeight"] floatValue]];
    startButton.titleLabel.font = timerControlFont;
    stopButton.titleLabel.font = timerControlFont;

    
    timerIndicatorGreenLabel.text = @"1:00";
    timerIndicatorYellowLabel.text = @"2:00";
    timerIndicatorRedLabel.text = @"3:00";
    timerProgressStopLabel.text = @"3:30";
    
    [view addSubview:timerIndicatorGreenLabel];
    [view addSubview:timerIndicatorYellowLabel];
    [view addSubview:timerIndicatorRedLabel];
    [view addSubview:self.timeIntervalView];
    [view addSubview:timerProgressView];
    [view addSubview:timerProgressStopLabel];
    [view addSubview:speechTypeSelectionButton];
    [view addSubview:startButton];
    [view addSubview:stopButton];
    [view addSubview:flagTriggerButton];
    
    self.view = view;
    self.timerIndicatorGreenLabel = timerIndicatorGreenLabel;
    self.timerIndicatorYellowLabel = timerIndicatorYellowLabel;
    self.timerIndicatorRedLabel = timerIndicatorRedLabel;
    self.timerProgressView = timerProgressView;
    self.timerProgressStopLabel = timerProgressStopLabel;
    self.timerProgressStopLabel = timerProgressStopLabel;
    self.speechTypeSelectionButton = speechTypeSelectionButton;
    self.startButton = startButton;
    self.stopButton = stopButton;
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
        _timeIntervalView.timeSeparator = [BSSpeechTimerModel timeComponentSeparator];
        _timeIntervalView.displayFont = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];
        BSHumanInterfaceParameter* params = [BSHumanInterfaceParameter defaultInstance];
        _timeIntervalView.backgroundColor = params[@"defaultBackgroundColor"];
        _timeIntervalView.textColor = params[@"defaultTextColor"];
    }
    return _timeIntervalView;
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
