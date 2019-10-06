//
//  BSSpeechTypeCellViewIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 08-07-13.
//
//

#import "BSSpeechTypeCellViewIOS.h"
#import "BSUserInterfaceDefaults.h"

#import "BSSpeechTimerModel.h"


@interface BSSpeechTypeCellViewIOS()

@property (nonatomic,weak) NSLayoutConstraint* redTimeLabelTrailingConstraint;

@end

@implementation BSSpeechTypeCellViewIOS {
}



+(CGFloat)defaultHeight
{
    static CGFloat defaultVerticalGap;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        NSDictionary* layoutMetrics = [params layoutMetrics];
        defaultVerticalGap = [layoutMetrics[@"defaultVerticalGapMetric"] floatValue];
    });
    UIFont* speechTypeFont = [self speechTypeFont];
    UIFont* timerLabelFont = [self timerLabelFont];
    
    CGFloat speechTypeHeight = [speechTypeFont lineHeight];
    CGFloat timerLabelHeight = [timerLabelFont lineHeight];
    CGFloat calculatedHeight = ceilf( (speechTypeHeight + defaultVerticalGap + timerLabelHeight + defaultVerticalGap) / 2 ) * 2;
    return calculatedHeight;
}

+(UIFont *)speechTypeFont
{
    return [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];
}

+(UIFont *)timerLabelFont
{
    return [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
}

-(void) contentSizeCategoryDidChange:(NSNotification*) notification
{
    _speechTypeLabel.font = [[self class] speechTypeFont];
    UIFont* timerLabelFont = [[self class] timerLabelFont];
    _greenTimeLabel.font = timerLabelFont;
    _yellowTimeLabel.font = timerLabelFont;
    _redTimeLabel.font = timerLabelFont;
}

-(void) populateFromTimerModel:(BSSpeechTimerModel*) timerModel
{
    self.speechTypeLabel.text = timerModel.speechTypeName;
    self.greenTimeLabel.text = timerModel.timeMarkGreenLabel;
    self.yellowTimeLabel.text = timerModel.timeMarkYellowLabel;
    self.redTimeLabel.text = timerModel.timeMarkRedLabel;
}

-(void)updateConstraints {
    [super updateConstraints];
    NSLayoutConstraint* redTimeLabelTrailingConstraint = self.redTimeLabelTrailingConstraint;
    if (redTimeLabelTrailingConstraint) {
        if(self.editing) {
            // move away from the "i" control
            redTimeLabelTrailingConstraint.constant = -8;
        } else {
            redTimeLabelTrailingConstraint.constant = 0;
        }
    }
}

-(void) setupContentView
{
    UIView* view = self.contentView;
    [view addSubview:self.greenTimeLabel];
    [view addSubview:self.yellowTimeLabel];
    [view addSubview:self.redTimeLabel];
    [view addSubview:self.speechTypeLabel];
    
    UILabel* speechTypeLabel = self.speechTypeLabel;
    UILabel* greenTimeLabel = self.greenTimeLabel;
    UILabel* yellowTimeLabel = self.yellowTimeLabel;
    UILabel* redTimeLabel = self.redTimeLabel;
    
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    NSDictionary* layoutMetrics = [params layoutMetrics];
    
    // layout subviews
    NSDictionary* viewBindings = NSDictionaryOfVariableBindings(view,speechTypeLabel,greenTimeLabel,yellowTimeLabel,redTimeLabel);
    [viewBindings enumerateKeysAndObjectsUsingBlock:^(id key, UIView* obj, BOOL *stop) {
        if (obj != view && [obj isKindOfClass:[UIView class]]) {
            obj.translatesAutoresizingMaskIntoConstraints = NO;
        }
    }];
    
    //const CGFloat timeLabelHeightRatio = [params[@"timeLabelHeightRatio"] floatValue];
    
    // horizontal layout
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|-[speechTypeLabel]-(>=0)-|" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|-[greenTimeLabel]-[yellowTimeLabel]-[redTimeLabel]" options:0 metrics:layoutMetrics views:viewBindings]];
    
    NSLayoutConstraint* redTimeLabelTrailingConstraint = [NSLayoutConstraint constraintWithItem:redTimeLabel attribute:NSLayoutAttributeTrailing relatedBy:NSLayoutRelationEqual toItem:view attribute:NSLayoutAttributeTrailingMargin multiplier:1 constant:0];
    [view addConstraint:redTimeLabelTrailingConstraint];
    self.redTimeLabelTrailingConstraint = redTimeLabelTrailingConstraint;
    
    [view addConstraint:[NSLayoutConstraint constraintWithItem:yellowTimeLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:greenTimeLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:redTimeLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:greenTimeLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    
    // vertical layout
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[speechTypeLabel]-defaultVerticalGapMetric@defaultVerticalGapPriority-[greenTimeLabel]-defaultVerticalGapMetric@defaultVerticalGapPriority-|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    //[view addConstraint:[NSLayoutConstraint constraintWithItem:greenTimeLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:view attribute:NSLayoutAttributeHeight multiplier:timeLabelHeightRatio constant:0]];
    
    [view addConstraint:[NSLayoutConstraint constraintWithItem:yellowTimeLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:greenTimeLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:redTimeLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:greenTimeLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    
    [view addConstraint:[NSLayoutConstraint constraintWithItem:yellowTimeLabel attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:greenTimeLabel attribute:NSLayoutAttributeBottom multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:redTimeLabel attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:greenTimeLabel attribute:NSLayoutAttributeBottom multiplier:1 constant:0]];
}



#pragma mark Factories

-(UILabel*) newTimerLabel
{
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    UILabel* label = [UILabel new];
    label.baselineAdjustment = UIBaselineAdjustmentAlignCenters;
    label.font = [[self class] timerLabelFont];
    label.adjustsFontSizeToFitWidth = YES;
    label.minimumScaleFactor = [params[@"timerLabelMinimumScaleRatio"] floatValue];
    label.textAlignment = NSTextAlignmentCenter;
    label.layer.cornerRadius = [params[@"timerIndicatorCellRoundedRectRadius"] floatValue];
    label.clipsToBounds = YES;
    return label;
}

-(UILabel *)newLabel
{
    UILabel* label = [UILabel new];
    label.contentMode = UIViewContentModeScaleAspectFit;
    label.baselineAdjustment = UIBaselineAdjustmentAlignBaselines;
    label.contentMode = UIViewContentModeScaleAspectFit;
    return label;
}

#pragma mark UITableViewCell


- (id)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier
{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self setupContentView];
        NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
        [nc addObserver:self selector:@selector(contentSizeCategoryDidChange:) name:UIContentSizeCategoryDidChangeNotification object:nil];
    }
    return self;
}

-(void)setEditing:(BOOL)editing animated:(BOOL)animated {
    [super setEditing:editing animated:animated];
    [self setNeedsUpdateConstraints];
}

-(void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated
{
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}



#pragma mark Property Access

-(UILabel *)greenTimeLabel
{
    if (!_greenTimeLabel) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];

        _greenTimeLabel = [self newTimerLabel];
        _greenTimeLabel.backgroundColor = params[@"timerIndicatorGreenBackgroundColor"];
        _greenTimeLabel.textColor = params[@"timerIndicatorGreenTextColor"];
    }
    return _greenTimeLabel;
}


-(UILabel *)yellowTimeLabel
{
    if (!_yellowTimeLabel) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        _yellowTimeLabel = [self newTimerLabel];
        _yellowTimeLabel.backgroundColor = params[@"timerIndicatorYellowBackgroundColor"];
        _yellowTimeLabel.textColor = params[@"timerIndicatorYellowTextColor"];
    }
    return _yellowTimeLabel;
}

-(UILabel *)redTimeLabel
{
    if (!_redTimeLabel) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        _redTimeLabel = [self newTimerLabel];
        _redTimeLabel.textColor = params[@"timerIndicatorRedTextColor"];
        _redTimeLabel.backgroundColor = params[@"timerIndicatorRedBackgroundColor"];
    }
    return _redTimeLabel;
}

-(UILabel *)speechTypeLabel
{
    if (!_speechTypeLabel) {
        _speechTypeLabel = [self newLabel];
        _speechTypeLabel.font = [[self class] speechTypeFont];
        if(@available(iOS 13,*))  {
            _speechTypeLabel.lineBreakMode = NSLineBreakByWordWrapping;
            _speechTypeLabel.numberOfLines = 0;
        }
    }
    return _speechTypeLabel;
}
@end
