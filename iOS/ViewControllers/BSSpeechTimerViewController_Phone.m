//
//  BSSpeechTimerViewController_Phone.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 29-06-13.
//
//
#import "BSHumanInterfaceParameter.h"
#import "BSSpeechTimerViewController_Phone.h"

@interface BSSpeechTimerViewController_Phone ()

@property (nonatomic,strong) NSArray* portraitSpecificLayoutConstraints;
@property (nonatomic,strong) NSArray* landscapeSpecificLayoutConstraints;

@end
@implementation BSSpeechTimerViewController_Phone


#pragma mark UIViewController

-(void)loadView
{
    BSHumanInterfaceParameter* params = [BSHumanInterfaceParameter defaultInstance];
    NSMutableDictionary* layoutMetrics = [params layoutMetrics];
    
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
    
    timerIndicatorGreenLabel.backgroundColor = params[@"timerIndicatorGreenBackgroundColor"];
    timerIndicatorYellowLabel.backgroundColor = params[@"timerIndicatorYellowBackgroundColor"];
    timerIndicatorRedLabel.backgroundColor = params[@"timerIndicatorRedBackgroundColor"];
    timerIndicatorGreenLabel.textColor = params[@"timerIndicatorGreenTextColor"];
    timerIndicatorYellowLabel.textColor = params[@"timerIndicatorYellowTextColor"];
    timerIndicatorRedLabel.textColor = params[@"timerIndicatorRedTextColor"];
    
    timerNumericDisplayLabel.textColor = params[@"defaultTextColor"];
    
    UIColor* defaultButtonBackgroundColor = params[@"defaultButtonBackgroundColor"];
    speechTypeSelectionButton.backgroundColor = defaultButtonBackgroundColor;
    flagTriggerButton.backgroundColor = defaultButtonBackgroundColor;
    
    UIColor* defaultTextColor = params[@"defaultTextColor"];
    [speechTypeSelectionButton setTitleColor:defaultTextColor forState:UIControlStateNormal];
    [flagTriggerButton setTitleColor:defaultTextColor forState:UIControlStateNormal];
    
    startButton.backgroundColor = params[@"startButtonBackgroundColor"];
    stopButton.backgroundColor = params[@"stopButtonBackgroundColor"];
    
    [startButton setTitleColor:params[@"startButtonTextColor"] forState:UIControlStateNormal];
    [stopButton setTitleColor:params[@"stopButtonTextColor"] forState:UIControlStateNormal];
    

    [startButton setTitle:NSLocalizedString(@"Start",@"Timer Button") forState:UIControlStateNormal];
    [stopButton setTitle:NSLocalizedString(@"Reset",@"Timer Button") forState:UIControlStateNormal];
    [speechTypeSelectionButton setTitle:NSLocalizedString(@"Speech Type", @"Timer Button") forState:UIControlStateNormal];
    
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
    
    UIFont* buttonFont = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline2];
    startButton.titleLabel.font = buttonFont;
    stopButton.titleLabel.font = buttonFont;
    speechTypeSelectionButton.titleLabel.font = buttonFont;
    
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

    
    NSMutableArray* portraitSpecificLayoutConstraints = [NSMutableArray new];
    NSMutableArray* landscapeSpecificLayoutConstraints = [NSMutableArray new];
    self.portraitSpecificLayoutConstraints = portraitSpecificLayoutConstraints;
    self.landscapeSpecificLayoutConstraints = landscapeSpecificLayoutConstraints;
    
    NSDictionary* viewBindings = NSDictionaryOfVariableBindings(view,timerIndicatorGreenLabel,timerIndicatorYellowLabel,timerIndicatorRedLabel,timerNumericDisplayLabel,timerProgressView,timerProgressStopLabel,speechTypeSelectionButton,startButton,stopButton,flagTriggerButton);
    [viewBindings enumerateKeysAndObjectsUsingBlock:^(id key, UIView* obj, BOOL *stop) {
        if (obj != view && [obj isKindOfClass:[UIView class]]) {
            obj.translatesAutoresizingMaskIntoConstraints = NO;
        }
    }];
    
    // horizontal constraints
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timerIndicatorGreenLabel]-timerIndicatorHorizontalGapMetric@timerIndicatorHorizontalGapPriority-[timerIndicatorYellowLabel]-timerIndicatorHorizontalGapMetric@timerIndicatorHorizontalGapPriority-[timerIndicatorRedLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    // width of the indicator lights
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    
    
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timerNumericDisplayLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timerProgressView]-[timerProgressStopLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[speechTypeSelectionButton]-defaultButtonHorizontalGapMetric@defaultButtonHorizontalGapPriority-[flagTriggerButton(timerFlagTriggerButtonWidthMetric)]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[startButton]-defaultButtonHorizontalGapMetric@defaultButtonHorizontalGapPriority-[stopButton]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:stopButton attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    
    
    // vertical constraints
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerProgressStopLabel attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:timerProgressView attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerProgressStopLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerProgressView attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];


    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeTop multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeTop multiplier:1 constant:0]];

    [portraitSpecificLayoutConstraints addObject:[NSLayoutConstraint constraintWithItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    
    [portraitSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-[timerIndicatorGreenLabel]-0-[timerNumericDisplayLabel]-0-[timerProgressView(timerProgressViewHeightMetric)]-defaultVerticalGapMetric@defaultVerticalGapPriority-[speechTypeSelectionButton(speechTypeSelectionButtonHeightMetric@speechTypeSelectionButtonHeightPriority)]-defaultButtonVerticalGapMetric@defaultButtonVerticalGapPriority-[startButton(timerControlButtonHeightMetric@timerControlButtonHeightPriority)]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    [landscapeSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[timerIndicatorGreenLabel(timerIndicatorLandscapeHeightMetric@timerIndicatorLandscapeHeightPriority)]-0-[timerNumericDisplayLabel]-0-[timerProgressView(timerProgressViewHeightMetric)]-defaultVerticalGapMetric@defaultVerticalGapPriority-[speechTypeSelectionButton(0)]-0-[startButton(0)]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    [view addConstraint:[NSLayoutConstraint constraintWithItem:stopButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:stopButton attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];

    [view addConstraint:[NSLayoutConstraint constraintWithItem:flagTriggerButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:speechTypeSelectionButton attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:flagTriggerButton attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:speechTypeSelectionButton attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];
    
    if (UIInterfaceOrientationIsPortrait([UIApplication sharedApplication].statusBarOrientation)) {
        [view addConstraints:portraitSpecificLayoutConstraints];
        self.edgesForExtendedLayout = UIExtendedEdgeNone;
        [self.tabBarController.tabBar setHidden:NO];
    } else {
        // landscape
        [view addConstraints:landscapeSpecificLayoutConstraints];
        self.edgesForExtendedLayout = UIExtendedEdgeAll;
        [self.tabBarController.tabBar setHidden:YES];
    }
}

-(void)viewDidLoad
{
    [super viewDidLoad];
    self.tabBarItem = [[UITabBarItem alloc] initWithTitle:NSLocalizedString(@"Timer",@"Tab Bar Item") image:nil selectedImage:nil];
}

- (void)willRotateToInterfaceOrientation:(UIInterfaceOrientation)toInterfaceOrientation duration:(NSTimeInterval)duration
{
    [super willRotateToInterfaceOrientation:toInterfaceOrientation duration:duration];
    UIInterfaceOrientation currentInterfaceOrientation = self.interfaceOrientation;
    UIView* view = self.view;
    if (UIInterfaceOrientationIsPortrait(currentInterfaceOrientation) && UIInterfaceOrientationIsLandscape(toInterfaceOrientation)) {
        // from portrait to landscape
        [view removeConstraints:self.portraitSpecificLayoutConstraints];
        [view addConstraints:self.landscapeSpecificLayoutConstraints];
        self.edgesForExtendedLayout = UIExtendedEdgeAll;
        [self.tabBarController.tabBar setHidden:YES];
    } else if(UIInterfaceOrientationIsLandscape(currentInterfaceOrientation) && UIInterfaceOrientationIsPortrait(toInterfaceOrientation)) {
        [view removeConstraints:self.landscapeSpecificLayoutConstraints];
        [view addConstraints:self.portraitSpecificLayoutConstraints];
        self.edgesForExtendedLayout = UIExtendedEdgeNone;
        [self.tabBarController.tabBar setHidden:NO];
    }
    
}

- (void)willAnimateRotationToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation duration:(NSTimeInterval)duration
{
    [super willAnimateRotationToInterfaceOrientation:interfaceOrientation duration:duration];
    [self setNeedsStatusBarAppearanceUpdate];
    if (UIInterfaceOrientationIsLandscape(interfaceOrientation)) {
        self.startButton.alpha = 0;
        self.stopButton.alpha = 0;
        self.speechTypeSelectionButton.alpha = 0;
        self.flagTriggerButton.alpha = 0;
    } else {
        self.startButton.alpha = 1;
        self.stopButton.alpha = 1;
        self.speechTypeSelectionButton.alpha = 1;
        self.flagTriggerButton.alpha = 1;
    }
}

-(BOOL)prefersStatusBarHidden
{
    return UIInterfaceOrientationIsLandscape(self.interfaceOrientation);
}
@end
