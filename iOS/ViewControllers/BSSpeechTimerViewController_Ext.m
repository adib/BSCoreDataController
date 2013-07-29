//
//  BSSpeechTimerViewController_Ext.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 29-07-13.
//
//
#import "FoundationAdditions.h"
#import "BSUserInterfaceDefaults.h"
#import "BSSpeechTimerViewController_Ext.h"
#import "BSTimeIntervalView.h"

@interface BSSpeechTimerViewController_Ext ()

@end

@implementation BSSpeechTimerViewController_Ext

#pragma mark Factories

-(UILabel*) newLabel
{
    UILabel* label = [UILabel new];
    // TODO common setup
    return label;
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
    UILabel* oratorNameLabel = self.oratorNameLabel;
    UILabel* speechTypeLabel = self.speechTypeLabel;
    BSTimeIntervalView* timeIntervalView = self.timeIntervalView;

    [view addSubview:oratorNameLabel];
    [view addSubview:speechTypeLabel];
    
    NSDictionary* viewBindings = NSDictionaryOfVariableBindings(timerIndicatorGreenLabel,timerIndicatorYellowLabel,timerIndicatorRedLabel,timeIntervalView,oratorNameLabel,speechTypeLabel);
    [viewBindings enumerateKeysAndObjectsUsingBlock:^(id key, UIView* obj, BOOL *stop) {
        if ([obj isKindOfClass:[UIView class]]) {
            obj.translatesAutoresizingMaskIntoConstraints = NO;
        }
    }];
    NSDictionary* layoutMetrics = [params layoutMetrics];

    
    // horizontal layout
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timerIndicatorGreenLabel]-timerIndicatorHorizontalGapMetric@timerIndicatorHorizontalGapPriority-[timerIndicatorYellowLabel]-timerIndicatorHorizontalGapMetric@timerIndicatorHorizontalGapPriority-[timerIndicatorRedLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    // width of the indicator lights
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];

    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timeIntervalView]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[speechTypeLabel]-[oratorNameLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];

    // vertical layout
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];

    [view addConstraint:[NSLayoutConstraint constraintWithItem:oratorNameLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:speechTypeLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    
    [timeIntervalView setContentCompressionResistancePriority:UILayoutPriorityFittingSizeLevel forAxis:UILayoutConstraintAxisVertical];

    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[timerIndicatorGreenLabel]-[timeIntervalView]-[speechTypeLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];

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

#pragma mark Property Access

-(UILabel *)oratorNameLabel
{
    if (!_oratorNameLabel) {
        _oratorNameLabel = [UILabel new];
        _oratorNameLabel.text = @"Orator Name"; // TODO: remove placeholder
    }
    return _oratorNameLabel;
}

-(UILabel *)speechTypeLabel
{
    if (!_speechTypeLabel) {
        _speechTypeLabel = [UILabel new];
        _speechTypeLabel.text = @"Speech Type";
    }
    return _speechTypeLabel;
}
@end
