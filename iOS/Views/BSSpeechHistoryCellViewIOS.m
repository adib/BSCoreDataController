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

@interface BSSpeechHistoryCellViewIOS ()

@property (nonatomic,strong) NSLayoutConstraint* oratorNameConstraint;

@property (nonatomic,strong) NSArray* oratorNamePresentConstraints;
@property (nonatomic,strong) NSArray* oratorNameMissingConstraints;


@end

@implementation BSSpeechHistoryCellViewIOS

+(UIFont *)speechStartTimeFont
{
    return [UIFont preferredFontForTextStyle:UIFontTextStyleFootnote];
}

+(UIFont *)speechDurationFont
{
    return [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];
}

+(UIFont*) oratorNameFont
{
    return [UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline];
}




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
    self.speechTypeLabel.text = timerModel.speechTypeName;
    self.speechStartTimeLabel.text = [[[self class] startTimeFormatter] stringFromDate:timerModel.startTime];
    if ([timerModel isKindOfClass:[BSSpeechLog class]]) {
        UIView* view = self.contentView;
        BSSpeechLog* log = (BSSpeechLog*) timerModel;
        NSString* oratorName = log.oratorName;
        if (oratorName.length == 0) {
            [view removeConstraints:self.oratorNamePresentConstraints];
            [self.oratorNameLabel removeFromSuperview];
            [view addConstraints:self.oratorNameMissingConstraints];
        } else {
            [view addSubview:self.oratorNameLabel];
            [view removeConstraints:self.oratorNameMissingConstraints];
            [view addConstraints:self.oratorNamePresentConstraints];
        }
        [self setNeedsUpdateConstraints];
        self.oratorNameLabel.text = oratorName.length > 0 ? oratorName : nil;
    }
    void(^configureSpeechDurationLabel)(int) = ^(int expectedNumberOfLines){
        if(@available(iOS 13,*)) {
            self.speechDurationLabel.lineBreakMode = NSLineBreakByWordWrapping;
            self.speechDurationLabel.numberOfLines = 0;
        } else {
            self.speechDurationLabel.numberOfLines = expectedNumberOfLines;
        }
    };
    
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    switch (timerModel.currentTimeMark) {
        case BSSpeechTimeMarkGreen:
            self.speechDurationLabel.textColor = params[@"timerIndicatorGreenTextColor"];
            self.speechDurationLabel.backgroundColor = params[@"timerIndicatorGreenBackgroundColor"];
            self.speechDurationLabel.text = timerModel.currentTimeLabel;
            configureSpeechDurationLabel(1);
            break;
        case BSSpeechTimeMarkYellow:
            self.speechDurationLabel.textColor = params[@"timerIndicatorYellowTextColor"];
            self.speechDurationLabel.backgroundColor = params[@"timerIndicatorYellowBackgroundColor"];
            self.speechDurationLabel.text = timerModel.currentTimeLabel;
            configureSpeechDurationLabel(1);
            break;
        case BSSpeechTimeMarkRed:
            self.speechDurationLabel.textColor = params[@"timerIndicatorRedTextColor"];
            self.speechDurationLabel.backgroundColor = params[@"timerIndicatorRedBackgroundColor"];
            self.speechDurationLabel.text = timerModel.currentTimeLabel;
            configureSpeechDurationLabel(1);
            break;
        case BSSpeechTimeMarkBlink:
        case BSSpeechTimeMarkStop:
            // set as red with an "overtimed" notice
            self.speechDurationLabel.textColor = params[@"timerIndicatorRedTextColor"];
            self.speechDurationLabel.backgroundColor = params[@"timerIndicatorRedBackgroundColor"];
            {
                NSDictionary* speechDurationLabelAttributes = @{
                                                       NSFontAttributeName : [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline]
                                                       };
                NSMutableAttributedString* speechDurationText = [[NSMutableAttributedString alloc] initWithString:BSNotNilString(timerModel.currentTimeLabel) attributes:speechDurationLabelAttributes];
                NSDictionary* speechDurationSubtitleAttributes = @{
                                                                NSFontAttributeName : [UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline]
                                                                };
                NSAttributedString* speechDurationSubtitleText  = [[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"\n%@",NSLocalizedString(@"blink", @"Time Duration Indicator")] attributes:speechDurationSubtitleAttributes];
                [speechDurationText appendAttributedString:speechDurationSubtitleText];
                self.speechDurationLabel.attributedText = speechDurationText;
                configureSpeechDurationLabel(2);
            }
            break;
        default:
            // not green, set background as transparent
            self.speechDurationLabel.textColor = params[@"defaultTextColor"];
            self.speechDurationLabel.backgroundColor = [UIColor clearColor];
            self.speechDurationLabel.text = timerModel.currentTimeLabel;
            configureSpeechDurationLabel(1);
            break;
    }
}


+(CGFloat) estimateHeightFromTimerModel:(BSSpeechTimerModel*) timerModel
{
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    NSDictionary* layoutMetrics = [params layoutMetrics];
    CGFloat defaultVerticalGap = [layoutMetrics[@"defaultVerticalGapMetric"] floatValue];

    CGFloat height = defaultVerticalGap;
    if ([timerModel isKindOfClass:[BSSpeechLog class]]) {
        BSSpeechLog* log = (BSSpeechLog*) timerModel;
        if (log.oratorName.length > 0) {
            height +=  [[[self class] oratorNameFont] lineHeight] + defaultVerticalGap;
        }
    }
    height +=  MAX([[self speechTypeFont] lineHeight],[[self speechDurationFont] lineHeight]) + defaultVerticalGap;
    return ceilf(height / 2) * 2;
}


#pragma UITableViewCell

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
    UILabel* oratorNameLabel = self.oratorNameLabel;
    UILabel* speechStartTimeLabel = self.speechStartTimeLabel;
    UILabel* speechDurationLabel = self.speechDurationLabel;

    [view addSubview:speechTypeLabel];
    [view addSubview:oratorNameLabel];
    [view addSubview:speechStartTimeLabel];
    [view addSubview:speechDurationLabel];

    
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    NSDictionary* layoutMetrics = [params layoutMetrics];
    
    // layout subviews
    NSDictionary* viewBindings = NSDictionaryOfVariableBindings(speechTypeLabel,oratorNameLabel,speechStartTimeLabel,speechDurationLabel);
    [viewBindings enumerateKeysAndObjectsUsingBlock:^(id key, UIView* obj, BOOL *stop) {
        if ([obj isKindOfClass:[UIView class]]) {
            obj.translatesAutoresizingMaskIntoConstraints = NO;
        }
    }];
    
    //const CGFloat timeLabelHeightRatio = [params[@"timeLabelHeightRatio"] floatValue];
    //
    // horizontal layout
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[speechStartTimeLabel]-[speechTypeLabel]->=defaultHorizontalGapMetric@defaultHorizontalGapPriority-[speechDurationLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];

    //
    // vertical layout
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-defaultVerticalGapMetric@defaultVerticalGapPriority-[speechStartTimeLabel]-defaultVerticalGapMetric@defaultVerticalGapPriority-|" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-defaultVerticalGapMetric@defaultVerticalGapPriority-[speechDurationLabel]-defaultVerticalGapMetric@defaultVerticalGapPriority-|" options:0 metrics:layoutMetrics views:viewBindings]];

    // square label or longer
    NSLayoutConstraint* squareLabelConstraint = [NSLayoutConstraint constraintWithItem:speechDurationLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationGreaterThanOrEqual toItem:speechDurationLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0];
    squareLabelConstraint.priority = UILayoutPriorityDefaultHigh;
    [view addConstraint:squareLabelConstraint];
    
    NSMutableArray* oratorNamePresentConstraints = [NSMutableArray new];
    [oratorNamePresentConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[speechTypeLabel]-0-[oratorNameLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [oratorNamePresentConstraints addObject:[NSLayoutConstraint constraintWithItem:oratorNameLabel attribute:NSLayoutAttributeLeading relatedBy:NSLayoutRelationEqual toItem:speechTypeLabel attribute:NSLayoutAttributeLeading multiplier:1 constant:0]];
    [oratorNamePresentConstraints addObject:[NSLayoutConstraint constraintWithItem:oratorNameLabel attribute:NSLayoutAttributeTrailing relatedBy:NSLayoutRelationEqual toItem:speechTypeLabel attribute:NSLayoutAttributeTrailing multiplier:1 constant:0]];
    self.oratorNamePresentConstraints = oratorNamePresentConstraints;
    [view addConstraints:oratorNamePresentConstraints];
    
    NSArray* oratorNameMissingConstraints = [NSLayoutConstraint constraintsWithVisualFormat:@"V:|[speechTypeLabel]|" options:0 metrics:layoutMetrics views:viewBindings];
    self.oratorNameMissingConstraints = oratorNameMissingConstraints;
}

#pragma mark Notification Handlers

-(void) contentSizeCategoryDidChange:(NSNotification*) notification
{
    [super contentSizeCategoryDidChange:notification];
    _speechDurationLabel.font = [[self class] speechDurationFont];
    _speechStartTimeLabel.font = [[self class] speechStartTimeFont];
    _oratorNameLabel.font = [[self class] oratorNameFont];
}



#pragma mark Property Access

-(UILabel *)oratorNameLabel
{
    if (!_oratorNameLabel) {
        _oratorNameLabel = [self newLabel];
        _oratorNameLabel.font = [[self class] oratorNameFont];
        if(@available(iOS 13,*))  {
            _oratorNameLabel.lineBreakMode = NSLineBreakByWordWrapping;
            _oratorNameLabel.numberOfLines = 0;
        }
    }
    return _oratorNameLabel;
}

-(UILabel *)speechDurationLabel
{
    if (!_speechDurationLabel) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];

        _speechDurationLabel = [self newLabel];
        _speechDurationLabel.font = [[self class] speechDurationFont];
        _speechDurationLabel.textAlignment = NSTextAlignmentCenter;
        _speechDurationLabel.numberOfLines = 1;
        _speechDurationLabel.baselineAdjustment = UIBaselineAdjustmentAlignCenters;
        _speechDurationLabel.adjustsFontSizeToFitWidth = YES;
        _speechDurationLabel.layer.cornerRadius = [params[@"timerIndicatorCellRoundedRectRadius"] floatValue];
        _speechDurationLabel.clipsToBounds = YES;
    }
    return _speechDurationLabel;
}

-(UILabel *)speechStartTimeLabel
{
    if (!_speechStartTimeLabel) {
        _speechStartTimeLabel = [self newLabel];
        _speechStartTimeLabel.font = [[self class] speechStartTimeFont];
        _speechStartTimeLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _speechStartTimeLabel;
}
@end
