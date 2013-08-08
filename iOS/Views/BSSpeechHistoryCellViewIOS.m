//
//  BSSpeechHistoryCellViewIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 18-07-13.
//
//
#import "FoundationAdditions.h"
#import "BSUserInterfaceDefaults.h"
#import "BSSpeechHistoryCellViewIOS.h"
#import "BSSpeechLog.h"

@implementation BSSpeechHistoryCellViewIOS

+(NSDateFormatter*) startTimeFormatter
{
    static NSDateFormatter* fmt;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        fmt = [NSDateFormatter new];
        fmt.dateStyle = NSDateFormatterNoStyle;
        fmt.timeStyle = NSDateFormatterShortStyle;
    });
    return fmt;
}


-(void)populateFromTimerModel:(BSSpeechTimerModel *)timerModel
{
    [super populateFromTimerModel:timerModel];
    self.speechStartTimeLabel.text = [[[self class] startTimeFormatter] stringFromDate:timerModel.startTime];
    self.speechDurationLabel.text = timerModel.currentTimeLabel;
    if ([timerModel isKindOfClass:[BSSpeechLog class]]) {
        BSSpeechLog* log = (BSSpeechLog*) timerModel;
        self.oratorNameLabel.text = log.oratorName;
    }
}

#pragma UITableViewCell

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        // Initialization code
    }
    return self;
}

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect
{
    // Drawing code
}
*/

#pragma BSSpeechTypeCellViewIOS

-(UIFont *)speechTypeFont
{
    return [UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline];
}

-(UIFont *)timerLabelFont
{
    return [UIFont preferredFontForTextStyle:UIFontTextStyleFootnote];
}


-(void) setupContentView
{
    UIView* view = self.contentView;
    UILabel* speechTypeLabel = self.speechTypeLabel;
    UILabel* greenTimeLabel = self.greenTimeLabel;
    UILabel* yellowTimeLabel = self.yellowTimeLabel;
    UILabel* redTimeLabel = self.redTimeLabel;
    UILabel* oratorNameLabel = self.oratorNameLabel;
    UILabel* speechStartTimeLabel = self.speechStartTimeLabel;
    UILabel* speechDurationLabel = self.speechDurationLabel;

    [view addSubview:speechTypeLabel];
    [view addSubview:greenTimeLabel];
    [view addSubview:yellowTimeLabel];
    [view addSubview:redTimeLabel];
    [view addSubview:oratorNameLabel];
    [view addSubview:speechStartTimeLabel];
    [view addSubview:speechDurationLabel];

    
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    NSDictionary* layoutMetrics = [params layoutMetrics];
    
    // layout subviews
    NSDictionary* viewBindings = NSDictionaryOfVariableBindings(speechTypeLabel,greenTimeLabel,yellowTimeLabel,redTimeLabel,oratorNameLabel,speechStartTimeLabel,speechDurationLabel);
    [viewBindings enumerateKeysAndObjectsUsingBlock:^(id key, UIView* obj, BOOL *stop) {
        if ([obj isKindOfClass:[UIView class]]) {
            obj.translatesAutoresizingMaskIntoConstraints = NO;
        }
    }];
    
    //const CGFloat timeLabelHeightRatio = [params[@"timeLabelHeightRatio"] floatValue];
    //
    // horizontal layout
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[oratorNameLabel]->=defaultHorizontalGapMetric@defaultHorizontalGapPriority-[speechDurationLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[speechTypeLabel]->=defaultHorizontalGapMetric@defaultHorizontalGapPriority-[speechDurationLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[greenTimeLabel]-[yellowTimeLabel]-[redTimeLabel]-defaultHorizontalGapMetric@defaultHorizontalGapPriority-[speechDurationLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    [view addConstraint:[NSLayoutConstraint constraintWithItem:yellowTimeLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:greenTimeLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:redTimeLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:greenTimeLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];

    // speech start time label
    [view addConstraint:[NSLayoutConstraint constraintWithItem:speechStartTimeLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:speechDurationLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:speechStartTimeLabel attribute:NSLayoutAttributeLeading relatedBy:NSLayoutRelationEqual toItem:speechDurationLabel attribute:NSLayoutAttributeLeading multiplier:1 constant:0]];

    
    // vertical layout
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[oratorNameLabel]-defaultVerticalGapMetric@defaultVerticalGapPriority-[speechTypeLabel]-defaultVerticalGapMetric@defaultVerticalGapPriority-[greenTimeLabel]-defaultVerticalGapMetric@defaultVerticalGapPriority-|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[speechDurationLabel]-[speechStartTimeLabel]" options:0 metrics:layoutMetrics views:viewBindings]];

    [view addConstraint:[NSLayoutConstraint constraintWithItem:greenTimeLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:view attribute:NSLayoutAttributeHeight multiplier:0.3f constant:0]];
    
    [view addConstraint:[NSLayoutConstraint constraintWithItem:yellowTimeLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:greenTimeLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:redTimeLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:greenTimeLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    
    [view addConstraint:[NSLayoutConstraint constraintWithItem:yellowTimeLabel attribute:NSLayoutAttributeBaseline relatedBy:NSLayoutRelationEqual toItem:greenTimeLabel attribute:NSLayoutAttributeBaseline multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:redTimeLabel attribute:NSLayoutAttributeBaseline relatedBy:NSLayoutRelationEqual toItem:greenTimeLabel attribute:NSLayoutAttributeBaseline multiplier:1 constant:0]];

    [view addConstraint:[NSLayoutConstraint constraintWithItem:speechStartTimeLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:greenTimeLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:speechStartTimeLabel attribute:NSLayoutAttributeBaseline relatedBy:NSLayoutRelationEqual toItem:greenTimeLabel attribute:NSLayoutAttributeBaseline multiplier:1 constant:0]];

    //[view addConstraint:[NSLayoutConstraint constraintWithItem:speechStartTimeLabel attribute:NSLayoutAttributeBaseline relatedBy:NSLayoutRelationEqual toItem:speechTypeLabel attribute:NSLayoutAttributeBaseline multiplier:1 constant:0]];
    //[view addConstraint:[NSLayoutConstraint constraintWithItem:speechDurationLabel attribute:NSLayoutAttributeBaseline relatedBy:NSLayoutRelationEqual toItem:speechTypeLabel attribute:NSLayoutAttributeBaseline multiplier:1 constant:0]];

}


#pragma mark Property Access

-(UILabel *)oratorNameLabel
{
    if (!_oratorNameLabel) {
        _oratorNameLabel = [self newLabel];
        _oratorNameLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];
    }
    return _oratorNameLabel;
}

-(UILabel *)speechDurationLabel
{
    if (!_speechDurationLabel) {
        _speechDurationLabel = [self newLabel];
        _speechDurationLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];
        _speechDurationLabel.textAlignment = NSTextAlignmentCenter;
        _speechDurationLabel.numberOfLines = 1;
        _speechDurationLabel.baselineAdjustment = UIBaselineAdjustmentAlignCenters;
        _speechDurationLabel.adjustsFontSizeToFitWidth = YES;
    }
    return _speechDurationLabel;
}

-(UILabel *)speechStartTimeLabel
{
    if (!_speechStartTimeLabel) {
        _speechStartTimeLabel = [self newLabel];
        _speechStartTimeLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleFootnote];
        _speechDurationLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _speechStartTimeLabel;
}
@end
