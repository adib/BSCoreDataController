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
#import "BSUserInterfaceDefaults.h"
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
    BSSpeechType* speechType = timerLogic.memento.speechType;
    
    self.timerIndicatorGreenLabel.text = BSNotNilString(speechType.timeMarkGreenLabel);
    self.timerIndicatorYellowLabel.text = BSNotNilString(speechType.timeMarkYellowLabel);
    self.timerIndicatorRedLabel.text = BSNotNilString(speechType.timeMarkRedLabel);
    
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


-(void) updateTimeMark:(NSNotification*) notification
{
    BSSpeechTimerLogic* timerLogic = notification.object;
    NSDictionary* userInfo = notification.userInfo;
    BSSpeechTimeMark lastTimeMark = [userInfo[BSSpeechTimerLogicPreviousTimeMarkKey] intValue];
    BSSpeechTimeMark currentTimeMark = [userInfo[BSSpeechTimerLogicCurrentTimeMarkKey] intValue];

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
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];

    // creation
    UIView* view = [UIView new];
    //UILabel* timerNumericDisplayLabel = [UILabel new];
    
    [view addSubview:self.timerIndicatorGreenLabel];
    [view addSubview:self.timerIndicatorYellowLabel];
    [view addSubview:self.timerIndicatorRedLabel];
    [view addSubview:self.timeIntervalView];
    [view addSubview:self.timerProgressView];
    [view addSubview:self.timerProgressStopLabel];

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
    
    BSSpeechTimerLogic* timerLogic = [BSSpeechTimerLogic defaultInstance];
    
    NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
    [nc addObserver:self selector:@selector(updateButtonTexts:) name:BSSpeechTimerLogicUpdateButtonTextsNotification object:timerLogic];
    [nc addObserver:self selector:@selector(updateTimerLightsText:) name:BSSpeechTimerLogicUpdateTimerLightsTextNotification object:timerLogic];
    [nc addObserver:self selector:@selector(updateTimerDisplay:) name:BSSpeechTimerLogicUpdateTimerDisplayNotification object:timerLogic];
    [nc addObserver:self selector:@selector(updateTimeMark:) name:BSSpeechTimerLogicUpdateTimeMarkNotification object:timerLogic];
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
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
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
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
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
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];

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
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];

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
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];

        _timerProgressStopLabel = [UILabel new];
        _timerProgressStopLabel.adjustsFontSizeToFitWidth = YES;
        _timerProgressStopLabel.numberOfLines = 1;
        _timerProgressStopLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleCaption1];
        _timerProgressStopLabel.text = BSNotNilString(timerLogic.memento.speechType.timeMarkBlinkLabel);

    }
    return _timerProgressStopLabel;
}


-(UILabel*) timerIndicatorGreenLabel
{
    if (!_timerIndicatorGreenLabel) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        BSSpeechTimerLogic* timerLogic = [BSSpeechTimerLogic defaultInstance];
        BSSpeechType* speechType = timerLogic.memento.speechType;
        
        _timerIndicatorGreenLabel = [self newTimerIndicatorLabel];
        _timerIndicatorGreenLabel.backgroundColor = params[@"timerIndicatorGreenBackgroundColor"];
        _timerIndicatorGreenLabel.textColor = params[@"timerIndicatorGreenTextColor"];
        _timerIndicatorGreenLabel.text = BSNotNilString(speechType.timeMarkGreenLabel);
    
    }
    return _timerIndicatorGreenLabel;
}


-(UILabel *)timerIndicatorYellowLabel
{
    if (!_timerIndicatorYellowLabel) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        BSSpeechTimerLogic* timerLogic = [BSSpeechTimerLogic defaultInstance];
        BSSpeechType* speechType = timerLogic.memento.speechType;

        _timerIndicatorYellowLabel = [self newTimerIndicatorLabel];
        _timerIndicatorYellowLabel.backgroundColor = params[@"timerIndicatorYellowBackgroundColor"];
        _timerIndicatorYellowLabel.textColor = params[@"timerIndicatorYellowTextColor"];
        _timerIndicatorYellowLabel.text = BSNotNilString(speechType.timeMarkYellowLabel);

    }
    return _timerIndicatorYellowLabel;
}


-(UILabel *)timerIndicatorRedLabel
{
    if (!_timerIndicatorRedLabel) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        BSSpeechTimerLogic* timerLogic = [BSSpeechTimerLogic defaultInstance];
        BSSpeechType* speechType = timerLogic.memento.speechType;

        _timerIndicatorRedLabel = [self newTimerIndicatorLabel];
        _timerIndicatorRedLabel.backgroundColor = params[@"timerIndicatorRedBackgroundColor"];
        _timerIndicatorRedLabel.textColor = params[@"timerIndicatorRedTextColor"];
        _timerIndicatorRedLabel.text = BSNotNilString(speechType.timeMarkRedLabel);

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
