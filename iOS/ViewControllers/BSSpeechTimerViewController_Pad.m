//
//  BSSpeechTimerViewController_Pad.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 01-07-13.
//
//
#import "FoundationAdditions.h"
#import "BSTimeIntervalView.h"

#import "UIExtras.h"
#import "BSSpeechTypeSelectionViewControllerIOS.h"
#import "BSSpeechTimerLogic.h"
#import "BSUserInterfaceDefaults.h"
#import "BSSpeechTimerViewController_Pad.h"

#import "BSSpeechHistoryListViewController_Pad.h"
#import "BSSpeechConfigViewController_Pad.h"
#import "BSSettingsViewController_Pad.h"


@interface BSSpeechTimerViewController_Pad ()<UIPopoverControllerDelegate>

@property (nonatomic,strong) NSArray* portraitSpecificLayoutConstraints;
@property (nonatomic,strong) NSArray* landscapeSpecificLayoutConstraints;

@property (nonatomic,strong,readonly) UIViewController* speechHistoryListViewController;

@property (nonatomic,strong,readonly) UIViewController* speechConfigViewController;
@property (nonatomic,strong,readonly) UIViewController* settingsViewController;

@property (nonatomic,strong) UIPopoverController* activePopoverController;

@property (nonatomic,strong) UIPopoverController* selectSpeechTypePopover;
@end

@implementation BSSpeechTimerViewController_Pad


-(UIPopoverController*) newPopoverControllerWithContentViewController:(UIViewController*) contentCtrl
{
    UIPopoverController* popover = [[UIPopoverController alloc] initWithContentViewController:contentCtrl];
    popover.delegate = self;
    return popover;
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
    [super loadView];

    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];

    UIView* view = self.view;
    UILabel* timerIndicatorGreenLabel = self.timerIndicatorGreenLabel;
    UILabel* timerIndicatorYellowLabel = self.timerIndicatorYellowLabel;
    UILabel* timerIndicatorRedLabel = self.timerIndicatorRedLabel;
    BSTimeIntervalView* timeIntervalView = self.timeIntervalView;
    UIProgressView* timerProgressView = self.timerProgressView;
    UILabel* timerProgressStopLabel = self.timerProgressStopLabel;
    UIButton* speechTypeSelectionButton = self.speechTypeSelectionButton;
    UIButton* startButton = self.startButton;
    UIButton* stopButton = self.stopButton;
    UIButton* flagTriggerButton = self.flagTriggerButton;

    // The TV-Out view controller doesn't have these subviews.
    [view addSubview:timerProgressView];
    [view addSubview:timerProgressStopLabel];
    [view addSubview:speechTypeSelectionButton];
    [view addSubview:startButton];
    [view addSubview:stopButton];
    [view addSubview:flagTriggerButton];

    
    UIButton* speechTypeListButton = [UIButton buttonWithType:UIButtonTypeSystem];
    UIButton* speechHistoryListButton = [UIButton buttonWithType:UIButtonTypeSystem];
    UIButton* settingsButton = [UIButton buttonWithType:UIButtonTypeSystem];
    UIButton* oratorNameButton = [UIButton buttonWithType:UIButtonTypeSystem];
    
    [speechHistoryListButton addTarget:self action:@selector(onSpeechHistoryButton:) forControlEvents:UIControlEventTouchUpInside];
    [speechTypeListButton addTarget:self action:@selector(onSpeechTypeListButton:) forControlEvents:UIControlEventTouchUpInside];
    [settingsButton addTarget:self action:@selector(onSettingsButton:) forControlEvents:UIControlEventTouchUpInside];
    
    self.speechTypeListButton = speechTypeListButton;
    self.speechHistoryListButton = speechHistoryListButton;
    self.speechTypeSelectionButton = speechTypeSelectionButton;
    self.oratorNameButton = oratorNameButton;
    
    UIColor* defaultTextColor = params[@"defaultTextColor"];
    UIColor* defaultButtonBackgroundColor = params[@"defaultButtonBackgroundColor"];

    speechHistoryListButton.backgroundColor = defaultButtonBackgroundColor;
    speechTypeListButton.backgroundColor = defaultButtonBackgroundColor;
    settingsButton.backgroundColor = defaultButtonBackgroundColor;
    oratorNameButton.backgroundColor = defaultButtonBackgroundColor;
    
    [speechHistoryListButton setTitleColor:defaultTextColor forState:UIControlStateNormal];
    [speechTypeListButton setTitleColor:defaultTextColor forState:UIControlStateNormal];
    [settingsButton setTitleColor:defaultTextColor forState:UIControlStateNormal];
    [oratorNameButton setTitleColor:defaultTextColor forState:UIControlStateNormal];
    
    [speechHistoryListButton setTitle:NSLocalizedString(@"History", @"Timer Control") forState:UIControlStateNormal];
    [speechTypeListButton setTitle:NSLocalizedString(@"Speech Types", @"Timer Control") forState:UIControlStateNormal];
    [settingsButton setTitle:NSLocalizedString(@"Settings",@"Timer Control") forState:UIControlStateNormal];
    [oratorNameButton setTitle:NSLocalizedString(@"Orator", @"Timer Control") forState:UIControlStateNormal];

    
    [view addSubview:speechTypeListButton];
    [view addSubview:speechHistoryListButton];
    [view addSubview:settingsButton];
    [view addSubview:oratorNameButton];
    
    self.edgesForExtendedLayout = UIExtendedEdgeNone;

    NSMutableDictionary* layoutMetrics = [params layoutMetrics];
    
    NSMutableArray* portraitSpecificLayoutConstraints = [NSMutableArray new];
    NSMutableArray* landscapeSpecificLayoutConstraints = [NSMutableArray new];
    self.portraitSpecificLayoutConstraints = portraitSpecificLayoutConstraints;
    self.landscapeSpecificLayoutConstraints = landscapeSpecificLayoutConstraints;
    
    NSDictionary* viewBindings = NSDictionaryOfVariableBindings(view,timerIndicatorGreenLabel,timerIndicatorYellowLabel,timerIndicatorRedLabel,timeIntervalView,timerProgressView,timerProgressStopLabel,speechTypeSelectionButton,startButton,stopButton,flagTriggerButton,speechTypeListButton,speechHistoryListButton,settingsButton,oratorNameButton);
    [viewBindings enumerateKeysAndObjectsUsingBlock:^(id key, UIView* obj, BOOL *stop) {
        if (obj != view && [obj isKindOfClass:[UIView class]]) {
            obj.translatesAutoresizingMaskIntoConstraints = NO;
        }
    }];
    
    
    // horizontal constraints
    [portraitSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timerIndicatorGreenLabel]-timerIndicatorHorizontalGapMetric@timerIndicatorHorizontalGapPriority-[timerIndicatorYellowLabel]-timerIndicatorHorizontalGapMetric@timerIndicatorHorizontalGapPriority-[timerIndicatorRedLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    [landscapeSpecificLayoutConstraints addObject:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeLeading relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeLeading multiplier:1 constant:0]];
    [landscapeSpecificLayoutConstraints addObject:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeLeading relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeLeading multiplier:1 constant:0]];

    
    // width of the indicator lights
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    
    [portraitSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timeIntervalView]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [landscapeSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timerIndicatorGreenLabel]-separatorHorizontalGapMetric@separatorHorizontalGapPriority-[timeIntervalView]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"[timerProgressView]-[timerProgressStopLabel]" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerProgressView attribute:NSLayoutAttributeLeading relatedBy:NSLayoutRelationEqual toItem:timeIntervalView attribute:NSLayoutAttributeLeading multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerProgressStopLabel attribute:NSLayoutAttributeTrailing relatedBy:NSLayoutRelationEqual toItem:timeIntervalView attribute:NSLayoutAttributeTrailing multiplier:1 constant:0]];
    
    [portraitSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"|[speechTypeSelectionButton]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [portraitSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"|[oratorNameButton]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [landscapeSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timerIndicatorGreenLabel]-separatorHorizontalGapMetric@separatorHorizontalGapPriority-[speechTypeSelectionButton]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [landscapeSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timerIndicatorGreenLabel]-separatorHorizontalGapMetric@separatorHorizontalGapPriority-[oratorNameButton]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    [portraitSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"[speechHistoryListButton(timerSetupButtonWidthMetric@timerSetupButtonWidthPriority)]-defaultButtonHorizontalGapMetric@defaultButtonHorizontalGapPriority-[speechTypeListButton]-defaultButtonHorizontalGapMetric@defaultButtonHorizontalGapPriority-[settingsButton]-0-[startButton]-0-[stopButton]-0-[flagTriggerButton(timerFlagTriggerButtonWidthMetric)]|" options:0 metrics:layoutMetrics views:viewBindings]];

    [landscapeSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timerIndicatorGreenLabel]-separatorHorizontalGapMetric@separatorHorizontalGapPriority-[speechHistoryListButton(timerSetupButtonWidthMetric@timerSetupButtonWidthPriority)]-defaultButtonHorizontalGapMetric@defaultButtonHorizontalGapPriority-[speechTypeListButton]-defaultButtonHorizontalGapMetric@defaultButtonHorizontalGapPriority-[settingsButton]-separatorHorizontalGapMetric@separatorHorizontalGapPriority-[startButton]-defaultButtonHorizontalGapMetric@defaultButtonHorizontalGapPriority-[stopButton]-separatorHorizontalGapMetric@separatorHorizontalGapPriority-[flagTriggerButton(timerFlagTriggerButtonWidthMetric)]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    [portraitSpecificLayoutConstraints addObject:[NSLayoutConstraint constraintWithItem:speechHistoryListButton attribute:NSLayoutAttributeLeading relatedBy:NSLayoutRelationEqual toItem:view attribute:NSLayoutAttributeLeading multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:flagTriggerButton attribute:NSLayoutAttributeTrailing relatedBy:NSLayoutRelationEqual toItem:view attribute:NSLayoutAttributeTrailing multiplier:1 constant:0]];

    [view addConstraint:[NSLayoutConstraint constraintWithItem:speechTypeListButton attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:speechHistoryListButton attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:settingsButton attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:speechHistoryListButton attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:stopButton attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];

    
    // vertical constraints
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerProgressStopLabel attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:timerProgressView attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerProgressStopLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerProgressView attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    
    [portraitSpecificLayoutConstraints addObject:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeTop multiplier:1 constant:0]];
    [portraitSpecificLayoutConstraints addObject:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeTop multiplier:1 constant:0]];
    
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    
    [portraitSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-[timerIndicatorGreenLabel]-0-[timeIntervalView]-0-[timerProgressView(timerProgressViewHeightMetric)]-separatorVerticalGapMetric@separatorVerticalGapPriority-[speechTypeSelectionButton(speechTypeSelectionButtonHeightMetric@speechTypeSelectionButtonHeightPriority)]-defaultButtonVerticalGapMetric@defaultButtonVerticalGapPriority-[oratorNameButton(speechTypeSelectionButtonHeightMetric@speechTypeSelectionButtonHeightPriority)]-separatorVerticalGapMetric@separatorVerticalGapPriority-[startButton(timerControlButtonHeightMetric@timerControlButtonHeightPriority)]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    [landscapeSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-[timerIndicatorRedLabel]-0-[timerIndicatorYellowLabel]-0-[timerIndicatorGreenLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [landscapeSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-[timeIntervalView]-0-[timerProgressView(timerProgressViewHeightMetric)]-separatorVerticalGapMetric@separatorVerticalGapPriority-[speechTypeSelectionButton(speechTypeSelectionButtonHeightMetric@speechTypeSelectionButtonHeightPriority)]-defaultButtonVerticalGapMetric@defaultButtonVerticalGapPriority-[oratorNameButton(speechTypeSelectionButtonHeightMetric@speechTypeSelectionButtonHeightPriority)]-separatorVerticalGapMetric@separatorVerticalGapPriority-[startButton(timerControlButtonHeightMetric@timerControlButtonHeightPriority)]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    [view addConstraint:[NSLayoutConstraint constraintWithItem:stopButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:stopButton attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];
    
    [view addConstraint:[NSLayoutConstraint constraintWithItem:flagTriggerButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:speechTypeListButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:speechHistoryListButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:settingsButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];

    [view addConstraint:[NSLayoutConstraint constraintWithItem:flagTriggerButton attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:view attribute:NSLayoutAttributeBottom multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:speechTypeListButton attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeBottom multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:speechHistoryListButton attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeBottom multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:settingsButton attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeBottom multiplier:1 constant:0]];

    
    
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

    if (UIInterfaceOrientationIsPortrait([UIApplication sharedApplication].statusBarOrientation)) {
        [view addConstraints:portraitSpecificLayoutConstraints];
    } else {
        // landscape
        [view addConstraints:landscapeSpecificLayoutConstraints];
    }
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



- (void)willRotateToInterfaceOrientation:(UIInterfaceOrientation)toInterfaceOrientation duration:(NSTimeInterval)duration
{
    [super willRotateToInterfaceOrientation:toInterfaceOrientation duration:duration];
    UIInterfaceOrientation currentInterfaceOrientation = self.interfaceOrientation;
    UIView* view = self.view;
    if (UIInterfaceOrientationIsPortrait(currentInterfaceOrientation) && UIInterfaceOrientationIsLandscape(toInterfaceOrientation)) {
        // from portrait to landscape
        [view removeConstraints:self.portraitSpecificLayoutConstraints];
        [view addConstraints:self.landscapeSpecificLayoutConstraints];
    } else if(UIInterfaceOrientationIsLandscape(currentInterfaceOrientation) && UIInterfaceOrientationIsPortrait(toInterfaceOrientation)) {
        [view removeConstraints:self.landscapeSpecificLayoutConstraints];
        [view addConstraints:self.portraitSpecificLayoutConstraints];
    }
}

- (void)willAnimateRotationToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation duration:(NSTimeInterval)duration
{
    [super willAnimateRotationToInterfaceOrientation:interfaceOrientation duration:duration];
    [self setNeedsStatusBarAppearanceUpdate];
    if (UIInterfaceOrientationIsLandscape(interfaceOrientation)) {
    } else {
    }
}

#pragma mark Properties

@synthesize speechHistoryListViewController = _speechHistoryListViewController;

-(UIViewController *)speechHistoryListViewController
{
    if (!_speechHistoryListViewController) {
        UIViewController* ctrl = [BSSpeechHistoryListViewController_Pad new];
        _speechHistoryListViewController = [[UINavigationController alloc] initWithRootViewController:ctrl];
    }
    return _speechHistoryListViewController;
}

@synthesize speechConfigViewController = _speechConfigViewController;

-(UIViewController *)speechConfigViewController
{
    if (!_speechConfigViewController) {
        UIViewController* ctrl = [BSSpeechConfigViewController_Pad new];
        _speechConfigViewController = [[UINavigationController alloc] initWithRootViewController:ctrl];
    }
    return _speechConfigViewController;
}

@synthesize settingsViewController = _settingsViewController;

-(UIViewController *)settingsViewController
{
    if (!_settingsViewController) {
        UIViewController* ctrl = [BSSettingsViewController_Pad new];
        _settingsViewController = [[UINavigationController alloc] initWithRootViewController:ctrl];
    }
    return _settingsViewController;
}


#pragma mark UIPopoverControllerDelegate


- (void)popoverControllerDidDismissPopover:(UIPopoverController *)popoverController
{
    if (popoverController == self.selectSpeechTypePopover) {
        [self selectSpeechTypeDone:nil];
        self.selectSpeechTypePopover = nil;
    }
}

#pragma mark Action Handlers

-(void) onSpeechHistoryButton:(id) sender
{
    UIPopoverController* popover = [self newPopoverControllerWithContentViewController:self.speechHistoryListViewController];
    self.activePopoverController = popover;
    [popover presentPopoverFromSender:sender permittedArrowDirections:UIPopoverArrowDirectionAny animated:YES];
}



-(void) onSpeechTypeListButton:(id) sender
{
    UIPopoverController* popover = [self newPopoverControllerWithContentViewController:self.speechConfigViewController];
    self.activePopoverController = popover;
    [popover presentPopoverFromSender:sender permittedArrowDirections:UIPopoverArrowDirectionAny animated:YES];
}


-(void) onSettingsButton:(id) sender
{
    UIPopoverController* popover = [self newPopoverControllerWithContentViewController:self.settingsViewController];
    self.activePopoverController = popover;
    [popover presentPopoverFromSender:sender permittedArrowDirections:UIPopoverArrowDirectionAny animated:YES];
}


-(void) selectSpeechType:(id) sender
{
    BSSpeechTimerLogic* timerLogic = [BSSpeechTimerLogic defaultInstance];
    BSSpeechTypeSelectionViewControllerIOS* selectionCtrl = [self newSpeechTypeSelectionViewController];
    UIPopoverController* popover = [self newPopoverControllerWithContentViewController:selectionCtrl];
    self.selectSpeechTypePopover = popover;
    [popover presentPopoverFromSender:sender permittedArrowDirections:UIPopoverArrowDirectionAny animated:YES];
    self.speechTypeSelectionViewController = selectionCtrl;

}

-(void) selectSpeechTypeDone:(id) sender
{
    BSSpeechTimerLogic* timerLogic = [BSSpeechTimerLogic defaultInstance];
    BSSpeechType* selectedSpeechType = self.speechTypeSelectionViewController.selectedSpeechType;
    if (selectedSpeechType) {
        [timerLogic selectSpeechType:selectedSpeechType];
    }
    self.speechTypeSelectionViewController = nil;
}


@end
