//
//  BSSpeechTimerViewControllerIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 29-06-13.
//
//
#import "BSHumanInterfaceParameter.h"
#import "BSSpeechTimerViewControllerIOS.h"

@interface BSSpeechTimerViewControllerIOS ()

@end

@implementation BSSpeechTimerViewControllerIOS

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
    BSHumanInterfaceParameter* params = [BSHumanInterfaceParameter defaultInstance];

    // creation
    UIView* view = [UIView new];
    UILabel* timerIndicatorGreenLabel = [UILabel new];
    UILabel* timerIndicatorYellowLabel = [UILabel new];
    UILabel* timerIndicatorRedLabel = [UILabel new];
    UILabel* timerNumericDisplayLabel = [UILabel new];
    UIProgressView* timerProgressView = [[UIProgressView alloc] initWithProgressViewStyle:UIProgressViewStyleDefault];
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
    
    timerNumericDisplayLabel.textColor = defaultTextColor;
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
    [speechTypeSelectionButton setTitle:NSLocalizedString(@"Speech Type",@"Speech type button label") forState:UIControlStateNormal];
    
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
    
    UIFont* timerIndicatorFont = [[UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline1] fontWithSize:[params[@"timerIndicatorFontHeight"] floatValue]];
    timerIndicatorGreenLabel.font = timerIndicatorFont;
    timerIndicatorYellowLabel.font = timerIndicatorFont;
    timerIndicatorRedLabel.font = timerIndicatorFont;
    
    timerNumericDisplayLabel.textAlignment  = NSTextAlignmentCenter;
    
    timerNumericDisplayLabel.adjustsFontSizeToFitWidth = YES;
    timerNumericDisplayLabel.numberOfLines = 1;
    timerNumericDisplayLabel.font = [[UIFont preferredFontForTextStyle:UIFontTextStyleHeadline1] fontWithSize:[params[@"timerNumericDisplayFontHeight"] floatValue]];
    
    timerProgressStopLabel.adjustsFontSizeToFitWidth = YES;
    timerProgressStopLabel.numberOfLines = 1;
    timerProgressStopLabel.adjustsLetterSpacingToFitWidth = YES;
    timerProgressStopLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleCaption1];
    
    //timerControlFontHeight
    
    UIFont* buttonFont = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline2];
    speechTypeSelectionButton.titleLabel.font = buttonFont;

    UIFont* timerControlFont = [buttonFont fontWithSize:[params[@"timerControlFontHeight"] floatValue]];
    startButton.titleLabel.font = timerControlFont;
    stopButton.titleLabel.font = timerControlFont;

    
    timerNumericDisplayLabel.text = @"0:00";
    timerIndicatorGreenLabel.text = @"1:00";
    timerIndicatorYellowLabel.text = @"2:00";
    timerIndicatorRedLabel.text = @"3:00";
    timerProgressStopLabel.text = @"3:30";
    
    [view addSubview:timerIndicatorGreenLabel];
    [view addSubview:timerIndicatorYellowLabel];
    [view addSubview:timerIndicatorRedLabel];
    [view addSubview:timerNumericDisplayLabel];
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
    self.timerNumericDisplayLabel = timerNumericDisplayLabel;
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
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
