//
//  BSSpeechTimerViewController_Pad.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 01-07-13.
//
//
#import <iAd/iAd.h>

#import "FoundationAdditions.h"
#import "BSTimeIntervalView.h"

#import "BSAdvertisingManager.h"

#import "UIExtras.h"
#import "BSSpeechTypeSelectionViewControllerIOS.h"
#import "BSSpeechTimerLogic.h"
#import "BSUserInterfaceDefaults.h"
#import "BSSpeechTimerViewController_Pad.h"
#import "BSSpeechTimerViewControllerIOS_Private.h"

#import "BSSpeechHistoryListViewController_Pad.h"
#import "BSSpeechConfigViewController_Pad.h"
#import "BSSettingsViewController_Pad.h"
#import "RouterSupport.h"



@interface BSSpeechTimerViewController_Pad ()

@property (nonatomic,weak) UIStackView* timeIndicatorContainerView;

@property (nonatomic,strong) NSArray* portraitSpecificLayoutConstraints;
@property (nonatomic,strong) NSArray* landscapeSpecificLayoutConstraints;

@property (nonatomic,strong) NSArray* adViewLayoutConstraints;

@end

@implementation BSSpeechTimerViewController_Pad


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
    [super loadView];

    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];

    UIView* view = self.containerView;
    BSTimeIntervalView* timerIndicatorGreenLabel = self.timerIndicatorGreenLabel;
    BSTimeIntervalView* timerIndicatorYellowLabel = self.timerIndicatorYellowLabel;
    BSTimeIntervalView* timerIndicatorRedLabel = self.timerIndicatorRedLabel;
    BSTimeIntervalView* timeIntervalView = self.timeIntervalView;
    UIProgressView* timerProgressView = self.timerProgressView;
    BSTimeIntervalView* timerProgressStopLabel = self.timerProgressStopLabel;
    UIButton* speechTypeSelectionButton = self.speechTypeSelectionButton;
    UIButton* startButton = self.startButton;
    UIButton* stopButton = self.stopButton;
    UIButton* flagTriggerButton = self.flagTriggerButton;

    UIStackView* timeIndicatorContainerView = [[UIStackView alloc] initWithArrangedSubviews:@[timerIndicatorGreenLabel,timerIndicatorYellowLabel,timerIndicatorRedLabel]];
    self.timeIndicatorContainerView = timeIndicatorContainerView;
    [view addSubview:timeIndicatorContainerView];
    
    // The TV-Out view controller doesn't have these subviews.
    [view addSubview:timerProgressView];
    [view addSubview:timerProgressStopLabel];
    [view addSubview:speechTypeSelectionButton];
    [view addSubview:startButton];
    [view addSubview:stopButton];
    [view addSubview:flagTriggerButton];

    
    UIButton* speechTypeListButton = [self newButton];
    UIButton* speechHistoryListButton = [self newButton];
    UIButton* settingsButton = [self newButton];
 

    [speechHistoryListButton addTarget:self action:@selector(onSpeechHistoryButton:) forControlEvents:UIControlEventTouchUpInside];
    [speechTypeListButton addTarget:self action:@selector(onSpeechTypeListButton:) forControlEvents:UIControlEventTouchUpInside];
    [settingsButton addTarget:self action:@selector(onSettingsButton:) forControlEvents:UIControlEventTouchUpInside];
    
    self.speechTypeListButton = speechTypeListButton;
    self.speechHistoryListButton = speechHistoryListButton;
    self.speechTypeSelectionButton = speechTypeSelectionButton;
    
    UIColor* defaultTextColor = params[@"defaultTextColor"];
    UIColor* defaultButtonBackgroundColor = params[@"defaultButtonBackgroundColor"];

    speechHistoryListButton.backgroundColor = defaultButtonBackgroundColor;
    speechTypeListButton.backgroundColor = defaultButtonBackgroundColor;
    settingsButton.backgroundColor = defaultButtonBackgroundColor;
    
    [speechHistoryListButton setTitleColor:defaultTextColor forState:UIControlStateNormal];
    [speechTypeListButton setTitleColor:defaultTextColor forState:UIControlStateNormal];
    [settingsButton setTitleColor:defaultTextColor forState:UIControlStateNormal];
    
    NSString* const speechHistoryListButtonTitle = NSLocalizedString(@"History", @"Timer Control");
    NSString* const speechTypeListButtonTitle = NSLocalizedString(@"Speech Types", @"Timer Control");
    NSString* const settingsButtonTitle = NSLocalizedString(@"Settings",@"Timer Control");
    
    [speechHistoryListButton setTitle:speechHistoryListButtonTitle forState:UIControlStateNormal];
    [speechTypeListButton setTitle:speechTypeListButtonTitle forState:UIControlStateNormal];
    [settingsButton setTitle:settingsButtonTitle forState:UIControlStateNormal];
    
    const CGSize speechHistoryListButtonSize = [self calculateMinimumButtonSizeForLabel:speechHistoryListButtonTitle];
    const CGSize speechTypeListButtonSize = [self calculateMinimumButtonSizeForLabel:speechTypeListButtonTitle];
    const CGSize settingsButtonSize = [self calculateMinimumButtonSizeForLabel:settingsButtonTitle];

    [view addSubview:speechTypeListButton];
    [view addSubview:speechHistoryListButton];
    [view addSubview:settingsButton];
    
    self.edgesForExtendedLayout = UIRectEdgeNone;
    NSMutableDictionary* layoutMetrics = [[params layoutMetrics] mutableCopy];
    layoutMetrics[@"controlButtonWidthPriority"] = @(UILayoutPriorityFittingSizeLevel);
    layoutMetrics[@"controlButtonHeightPriority"] = @(UILayoutPriorityFittingSizeLevel);

    const CGSize timerControlSize = [self calculateMinimumTimerControlSizeForButton:stopButton];
    layoutMetrics[@"minimumTimerControlWidthMetric"] = @(timerControlSize.width);
    layoutMetrics[@"minimumTimerControlHeightMetric"] = @(timerControlSize.height);
    
    
    timeIndicatorContainerView.distribution = UIStackViewDistributionFillEqually;
    timeIndicatorContainerView.spacing = [layoutMetrics[@"timerIndicatorHorizontalGapMetric"] floatValue];
    
    NSMutableArray* portraitSpecificLayoutConstraints = [NSMutableArray new];
    NSMutableArray* landscapeSpecificLayoutConstraints = [NSMutableArray new];
    self.portraitSpecificLayoutConstraints = portraitSpecificLayoutConstraints;
    self.landscapeSpecificLayoutConstraints = landscapeSpecificLayoutConstraints;
    
    NSDictionary* viewBindings = NSDictionaryOfVariableBindings(view,timerIndicatorGreenLabel,timerIndicatorYellowLabel,timerIndicatorRedLabel,timeIntervalView,timerProgressView,timerProgressStopLabel,speechTypeSelectionButton,startButton,stopButton,flagTriggerButton,speechTypeListButton,speechHistoryListButton,settingsButton,timeIndicatorContainerView);
    [viewBindings enumerateKeysAndObjectsUsingBlock:^(id key, UIView* obj, BOOL *stop) {
        if (obj != view && [obj isKindOfClass:[UIView class]]) {
            obj.translatesAutoresizingMaskIntoConstraints = NO;
        }
    }];
    
    //
    // --- horizontal constraints
    [portraitSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|[timeIndicatorContainerView]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [portraitSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timeIntervalView]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [landscapeSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|[timeIndicatorContainerView]-separatorHorizontalGapMetric@separatorHorizontalGapPriority-[timeIntervalView]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"[timerProgressView]-[timerProgressStopLabel(>=timerProgressStopLabelMinWidthMetric)]" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerProgressView attribute:NSLayoutAttributeLeading relatedBy:NSLayoutRelationEqual toItem:timeIntervalView attribute:NSLayoutAttributeLeading multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerProgressStopLabel attribute:NSLayoutAttributeTrailing relatedBy:NSLayoutRelationEqual toItem:timeIntervalView attribute:NSLayoutAttributeTrailing multiplier:1 constant:0]];
    
    [portraitSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"|[flagTriggerButton(>=timerFlagTriggerButtonWidthMetric)]-separatorHorizontalGapMetric@separatorHorizontalGapPriority-[speechTypeSelectionButton]|" options:0 metrics:layoutMetrics views:viewBindings]];

    [flagTriggerButton setContentHuggingPriority:UILayoutPriorityDefaultHigh forAxis:UILayoutConstraintAxisHorizontal];
    
    NSLayoutConstraint* const speechTypeListButtonWidthConstraint = [NSLayoutConstraint constraintWithItem:speechTypeListButton attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationGreaterThanOrEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:speechTypeListButtonSize.width];
    speechTypeListButtonWidthConstraint.priority = UILayoutPriorityFittingSizeLevel;
    [view addConstraint:speechTypeListButtonWidthConstraint];
    
    NSLayoutConstraint* const speechHistoryListButtonWidthConstraint = [NSLayoutConstraint constraintWithItem:speechHistoryListButton attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationGreaterThanOrEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:speechHistoryListButtonSize.width];
    speechHistoryListButtonWidthConstraint.priority = UILayoutPriorityFittingSizeLevel;
    [view addConstraint:speechHistoryListButtonWidthConstraint];
    
    NSLayoutConstraint* const settingsButtonWidthConstraint = [NSLayoutConstraint constraintWithItem:settingsButton attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationGreaterThanOrEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:settingsButtonSize.width];
    settingsButtonWidthConstraint.priority = UILayoutPriorityFittingSizeLevel;
    [view addConstraint:settingsButtonWidthConstraint];

    [landscapeSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timeIndicatorContainerView]-separatorHorizontalGapMetric@separatorHorizontalGapPriority-[speechTypeSelectionButton]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    // portrait button bars
    [portraitSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"[speechHistoryListButton(timerSetupButtonWidthMetric@timerSetupButtonWidthPriority)]-defaultButtonHorizontalGapMetric@defaultButtonHorizontalGapPriority-[speechTypeListButton]-defaultButtonHorizontalGapMetric@defaultButtonHorizontalGapPriority-[settingsButton]-separatorHorizontalGapMetric@separatorHorizontalGapPriority-[startButton]-0-[stopButton]|" options:0 metrics:layoutMetrics views:viewBindings]];

    // landscape button bars
    [landscapeSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timeIndicatorContainerView]-separatorHorizontalGapMetric@separatorHorizontalGapPriority-[flagTriggerButton(timerFlagTriggerButtonWidthMetric)]-separatorHorizontalGapMetric@separatorHorizontalGapPriority-[speechHistoryListButton(timerSetupButtonWidthMetric@timerSetupButtonWidthPriority)]-defaultButtonHorizontalGapMetric@defaultButtonHorizontalGapPriority-[speechTypeListButton]-defaultButtonHorizontalGapMetric@defaultButtonHorizontalGapPriority-[settingsButton]-separatorHorizontalGapMetric@separatorHorizontalGapPriority-[startButton(>=minimumTimerControlWidthMetric)]-defaultButtonHorizontalGapMetric@defaultButtonHorizontalGapPriority-[stopButton(>=minimumTimerControlWidthMetric)]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    [portraitSpecificLayoutConstraints addObject:[NSLayoutConstraint constraintWithItem:speechHistoryListButton attribute:NSLayoutAttributeLeading relatedBy:NSLayoutRelationEqual toItem:view attribute:NSLayoutAttributeLeading multiplier:1 constant:0]];

    [view addConstraint:[NSLayoutConstraint constraintWithItem:speechTypeListButton attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:speechHistoryListButton attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:settingsButton attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:speechHistoryListButton attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:stopButton attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];

    [timeIntervalView setContentHuggingPriority:UILayoutPriorityFittingSizeLevel-10 forAxis:UILayoutConstraintAxisHorizontal];

    [stopButton setContentCompressionResistancePriority:UILayoutPriorityDefaultHigh forAxis:UILayoutConstraintAxisHorizontal];
    [startButton setContentCompressionResistancePriority:UILayoutPriorityDefaultHigh forAxis:UILayoutConstraintAxisHorizontal];
    
    //
    // --- vertical constraints
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerProgressView  attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:timerProgressStopLabel attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerProgressStopLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationGreaterThanOrEqual toItem:timerProgressView  attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    
    
    // square indicators
    void (^addSquareConstraint)(UIView*) = ^(UIView* item) {
        NSLayoutConstraint* constraint = [NSLayoutConstraint constraintWithItem:item attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:item attribute:NSLayoutAttributeWidth multiplier:1 constant:0];
        constraint.priority = UILayoutPriorityDefaultHigh;
        [view addConstraint:constraint];
    };
    addSquareConstraint(timerIndicatorGreenLabel);
    addSquareConstraint(timerIndicatorYellowLabel);
    addSquareConstraint(timerIndicatorRedLabel);

    [portraitSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[timeIndicatorContainerView]-0-[timeIntervalView]-0-[timerProgressStopLabel(>=timerProgressViewHeightMetric)]-separatorVerticalGapMetric@separatorVerticalGapPriority-[speechTypeSelectionButton(>=speechTypeSelectionButtonHeightMetric)]-separatorVerticalGapMetric@separatorVerticalGapPriority-[startButton(>=minimumTimerControlHeightMetric@timerControlButtonHeightPriority)]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    [landscapeSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-0-[timeIndicatorContainerView]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    
    [landscapeSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[timeIntervalView]-0-[timerProgressStopLabel(>=timerProgressViewHeightMetric)]-separatorVerticalGapMetric@separatorVerticalGapPriority-[speechTypeSelectionButton(>=speechTypeSelectionButtonHeightMetric@speechTypeSelectionButtonHeightPriority)]-separatorVerticalGapMetric@separatorVerticalGapPriority-[startButton(>=minimumTimerControlHeightMetric@timerControlButtonHeightPriority)]|" options:0 metrics:layoutMetrics views:viewBindings]];


    [view addConstraint:[NSLayoutConstraint constraintWithItem:stopButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:stopButton attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];
    
    [startButton setContentCompressionResistancePriority:UILayoutPriorityDefaultHigh+1 forAxis:UILayoutConstraintAxisVertical];
    [stopButton setContentCompressionResistancePriority:UILayoutPriorityDefaultHigh+1 forAxis:UILayoutConstraintAxisVertical];

    [startButton setContentHuggingPriority:UILayoutPriorityDefaultLow-2 forAxis:UILayoutConstraintAxisVertical];
    [stopButton setContentHuggingPriority:UILayoutPriorityDefaultLow-2 forAxis:UILayoutConstraintAxisVertical];

    [portraitSpecificLayoutConstraints addObject:[NSLayoutConstraint constraintWithItem:flagTriggerButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:speechTypeSelectionButton attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [landscapeSpecificLayoutConstraints addObject:[NSLayoutConstraint constraintWithItem:flagTriggerButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    
    [view addConstraint:[NSLayoutConstraint constraintWithItem:speechTypeListButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationGreaterThanOrEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:speechTypeListButtonSize.height]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:speechHistoryListButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationGreaterThanOrEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:speechHistoryListButtonSize.height]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:settingsButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationGreaterThanOrEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:settingsButtonSize.height]];

    [view addConstraint:[NSLayoutConstraint constraintWithItem:speechTypeListButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:speechHistoryListButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:settingsButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];

    [speechTypeListButton setContentCompressionResistancePriority:UILayoutPriorityDefaultHigh+2 forAxis:UILayoutConstraintAxisVertical];
    [flagTriggerButton setContentCompressionResistancePriority:UILayoutPriorityDefaultHigh+2 forAxis:UILayoutConstraintAxisVertical];
    [speechHistoryListButton setContentCompressionResistancePriority:UILayoutPriorityDefaultHigh+2 forAxis:UILayoutConstraintAxisVertical];

    [portraitSpecificLayoutConstraints addObject:[NSLayoutConstraint constraintWithItem:flagTriggerButton attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:speechTypeSelectionButton attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];
    [landscapeSpecificLayoutConstraints addObject:[NSLayoutConstraint constraintWithItem:flagTriggerButton attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:view attribute:NSLayoutAttributeBottom multiplier:1 constant:0]];
    
    [view addConstraint:[NSLayoutConstraint constraintWithItem:speechTypeListButton attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeBottom multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:speechHistoryListButton attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeBottom multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:settingsButton attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeBottom multiplier:1 constant:0]];

    [stopButton setContentCompressionResistancePriority:UILayoutPriorityDefaultHigh forAxis:UILayoutConstraintAxisVertical];
    [startButton setContentCompressionResistancePriority:UILayoutPriorityDefaultHigh forAxis:UILayoutConstraintAxisVertical];

    //
    // --- layout end
    
    BOOL isLandscape = [self isLandscape];
    if (!isLandscape) {
        // portrait
        timeIndicatorContainerView.axis = UILayoutConstraintAxisHorizontal;
        [view addConstraints:portraitSpecificLayoutConstraints];
        self.edgesForExtendedLayout = UIRectEdgeNone;
        [self.tabBarController.tabBar setHidden:NO];
    } else {
        // landscape
        timeIndicatorContainerView.axis = UILayoutConstraintAxisVertical;
        [view addConstraints:landscapeSpecificLayoutConstraints];
        self.edgesForExtendedLayout = UIRectEdgeNone;
        [self.tabBarController.tabBar setHidden:YES];
    }

    if (!isLandscape) {
        [view addConstraints:portraitSpecificLayoutConstraints];
    } else {
        // landscape
        [view addConstraints:landscapeSpecificLayoutConstraints];
    }
    
    [timeIntervalView setContentHuggingPriority:UILayoutPriorityFittingSizeLevel-10 forAxis:UILayoutConstraintAxisVertical];
    [speechTypeSelectionButton setContentHuggingPriority:UILayoutPriorityDefaultHigh forAxis:UILayoutConstraintAxisVertical];
    
    if ([params[@"poseForLaunchImage"] boolValue]) {
        timeIntervalView.hidden = YES;
        [startButton setTitle:@"" forState:UIControlStateNormal];
        [stopButton setTitle:@"" forState:UIControlStateNormal];
        [speechTypeSelectionButton setTitle:@"" forState:UIControlStateNormal];
        [speechHistoryListButton setTitle:@"" forState:UIControlStateNormal];
        [speechTypeListButton setTitle:@"" forState:UIControlStateNormal];
        [flagTriggerButton setTitle:@"" forState:UIControlStateNormal];
        [settingsButton setTitle:@"" forState:UIControlStateNormal];
//        timerProgressStopLabel.text = @"    ";
//        timerIndicatorGreenLabel.text = @"";
//        timerIndicatorYellowLabel.text = @"";
//        timerIndicatorRedLabel.text = @"";
    }
}


-(void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    [[BSAdvertisingManager defaultInstance] setDelegate:self animated:animated];
}


- (void)viewWillTransitionToSize:(CGSize)size
       withTransitionCoordinator:(id<UIViewControllerTransitionCoordinator>)coordinator
{
    BOOL currentIsLandscape = [self isLandscape];
    BOOL nextIsLandscape = size.width > size.height;
    UIView* view = self.containerView;
    UIStackView* timeIndicatorContainerView = self.timeIndicatorContainerView;
    if (!currentIsLandscape && nextIsLandscape) {
        // from portrait to landscape
        timeIndicatorContainerView.axis = UILayoutConstraintAxisVertical;
        [view removeConstraints:self.portraitSpecificLayoutConstraints];
        [view addConstraints:self.landscapeSpecificLayoutConstraints];
    } else if(currentIsLandscape && !nextIsLandscape) {
        timeIndicatorContainerView.axis = UILayoutConstraintAxisHorizontal;
        [view removeConstraints:self.landscapeSpecificLayoutConstraints];
        [view addConstraints:self.portraitSpecificLayoutConstraints];
    }
    [view setNeedsUpdateConstraints];
    [view setNeedsLayout];
    [super viewWillTransitionToSize:size withTransitionCoordinator:coordinator];
    [coordinator animateAlongsideTransition:^(id<UIViewControllerTransitionCoordinatorContext>  _Nonnull context) {
        [view layoutIfNeeded];
        [self setNeedsStatusBarAppearanceUpdate];
    } completion:^(id<UIViewControllerTransitionCoordinatorContext>  _Nonnull context) {
    }];
}

#pragma mark Properties



#pragma mark BSAdvertisingManagerDelegate

-(BOOL) advertisingManagerShouldDisplayAd:(BSAdvertisingManager*) mgr
{
    return YES;
}

-(BOOL) advertisingManager:(BSAdvertisingManager*) mgr displayBannerAdView:(UIView*) adView animated:(BOOL) animated

{
    if(!adView) {
        DDLogDebug(@"Will not display a nil ad view");
        return NO;
    }
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    NSDictionary* layoutMetrics = [params layoutMetrics];
    UIView* timeIntervalView = self.timeIntervalView;
    UIView* timerProgressView = self.timerProgressView;
    UIView* view = timeIntervalView.superview;

    CGRect timeIntervalViewFrame = timeIntervalView.frame;
    CGRect timerProgressViewFrame = timerProgressView.frame;
    
    CGRect adViewFinalFrame;
    adViewFinalFrame.size.height = [layoutMetrics[@"adViewHeightMetric"] floatValue];
    adViewFinalFrame.size.width = timeIntervalViewFrame.size.width;
    adViewFinalFrame.origin.x = timeIntervalViewFrame.origin.x;
    adViewFinalFrame.origin.y = timeIntervalViewFrame.origin.y + timeIntervalViewFrame.size.height - adViewFinalFrame.size.height-timerProgressViewFrame.size.height;
    
    [view insertSubview:adView aboveSubview:timeIntervalView];
    void(^positionInitialLocation)(void) =  ^{
        CGRect adViewInitialFrame = adViewFinalFrame;
        // place off-screen just below the tab bar
        adViewInitialFrame.origin.x = adViewInitialFrame.origin.x + adViewFinalFrame.size.width;
        adView.frame = adViewInitialFrame;
    };
    
    void(^positionFinalLocation)(void) = ^{
        adView.frame = adViewFinalFrame;
    };
    
    void(^completeSetup)(void)  = ^{
        adView.translatesAutoresizingMaskIntoConstraints = NO;
        NSMutableArray* layoutConstraints = [NSMutableArray new];
        //NSDictionary* viewBindings = NSDictionaryOfVariableBindings(view,adView,timeIntervalView);
        [layoutConstraints addObject:[NSLayoutConstraint constraintWithItem:adView attribute:NSLayoutAttributeLeft relatedBy:NSLayoutRelationEqual toItem:timeIntervalView attribute:NSLayoutAttributeLeft multiplier:1 constant:0]];
        [layoutConstraints addObject:[NSLayoutConstraint constraintWithItem:adView attribute:NSLayoutAttributeRight relatedBy:NSLayoutRelationEqual toItem:timeIntervalView attribute:NSLayoutAttributeRight multiplier:1 constant:0]];
        [layoutConstraints addObject:[NSLayoutConstraint constraintWithItem:adView attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:timerProgressView attribute:NSLayoutAttributeTop multiplier:1 constant:-timerProgressViewFrame.size.height]];
        [layoutConstraints addObject:[NSLayoutConstraint constraintWithItem:adView attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:adViewFinalFrame.size.height]];

        [view addConstraints:layoutConstraints];
        self.adViewLayoutConstraints = layoutConstraints;
    };
    
    if (animated) {
        positionInitialLocation();
        [UIView animateWithDuration:[params[@"adViewAnimationInterval"] doubleValue] animations:^{
            positionFinalLocation();
        } completion:^(BOOL finished) {
            completeSetup();
        }];
    } else {
        positionFinalLocation();
        completeSetup();
    }
    return YES;
}

-(BOOL) advertisingManager:(BSAdvertisingManager*) mgr removeBannerAdView:(UIView*) adView animated:(BOOL) animated
{
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    UIView* view = adView.superview;
    if (!view) {
        return NO;
    }
    
    CGRect viewBounds = view.bounds;
    CGRect adViewFinalFrame = adView.frame;
    adViewFinalFrame.origin.y = viewBounds.origin.y + viewBounds.size.height;
    
    void(^positionFinalLocation)(void) = ^{
        adView.frame = adViewFinalFrame;
    };
    
    void(^completeSetup)(void)  = ^{
        [adView removeFromSuperview];
        self.adViewLayoutConstraints = nil;
    };
    
    NSArray* layoutConstraints = self.adViewLayoutConstraints;
    if (layoutConstraints) {
        [view removeConstraints:layoutConstraints];
    }
    if (animated) {
        [UIView animateWithDuration:[params[@"adViewAnimationInterval"] doubleValue] animations:^{
            positionFinalLocation();
        } completion:^(BOOL finished) {
            completeSetup();
        }];
    } else {
        positionFinalLocation();
        completeSetup();
    }
    return YES;
}


#pragma mark UIPopoverPresentationControllerDelegate



#pragma mark Action Handlers

-(void) onSpeechHistoryButton:(id) sender
{
    [self.presenter showSpeechHistoryFrom:self];
}


-(void) onSpeechTypeListButton:(id) sender
{
    [self.presenter showSpeechConfigFrom:self];
}

-(void) onSettingsButton:(id) sender
{
    [self.presenter showSettingsFrom:self];
}


@end
