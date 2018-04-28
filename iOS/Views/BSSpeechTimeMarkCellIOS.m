//
//  BSSpeechTimeMarkCellIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 13-07-13.
//
//

#import "BSSpeechTimeMarkCellIOS.h"
#import "BSUserInterfaceDefaults.h"

@interface BSSpeechTimeMarkCellIOS ()


@end

@implementation BSSpeechTimeMarkCellIOS


- (id)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier
{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.selectionStyle = UITableViewCellSelectionStyleBlue;
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        
        // Initialization code
        UILabel* timerIndicatorGreenLabel = [UILabel new];
        UILabel* timerIndicatorYellowLabel = [UILabel new];
        UILabel* timerIndicatorRedLabel = [UILabel new];
        UILabel* timerNumericDisplayLabel = [UILabel new];
        
        self.timerIndicatorGreenLabel = timerIndicatorGreenLabel;
        self.timerIndicatorRedLabel = timerIndicatorRedLabel;
        self.timerIndicatorYellowLabel = timerIndicatorYellowLabel;
        self.timerNumericDisplayLabel = timerNumericDisplayLabel;
        
        UIView* view = self.contentView;
        [view addSubview:timerIndicatorGreenLabel];
        [view addSubview:timerIndicatorYellowLabel];
        [view addSubview:timerIndicatorRedLabel];
        [view addSubview:timerNumericDisplayLabel];
        const CGFloat timeLabelRadius = [params[@"timerIndicatorCellRoundedRectRadius"] floatValue];
        
        UIFont* labelFont = [[self class] labelFont];
        void(^setupLabel)(UILabel* label) = ^(UILabel* label) {
            label.adjustsFontSizeToFitWidth = YES;
            label.textAlignment = NSTextAlignmentCenter;
            label.layer.cornerRadius = timeLabelRadius;
            label.font = labelFont;
            label.clipsToBounds = YES;
        };
        setupLabel(timerIndicatorGreenLabel);
        setupLabel(timerIndicatorYellowLabel);
        setupLabel(timerIndicatorRedLabel);
        
        timerNumericDisplayLabel.adjustsFontSizeToFitWidth = YES;
        timerNumericDisplayLabel.font = labelFont;
        timerNumericDisplayLabel.textAlignment = NSTextAlignmentCenter;
        [timerNumericDisplayLabel setContentCompressionResistancePriority:UILayoutPriorityDefaultLow forAxis:UILayoutConstraintAxisHorizontal];
        
        // layout
        NSDictionary* viewBindings = NSDictionaryOfVariableBindings(view,timerIndicatorGreenLabel,timerIndicatorYellowLabel,timerIndicatorRedLabel,timerNumericDisplayLabel);
        [viewBindings enumerateKeysAndObjectsUsingBlock:^(id key, UIView* obj, BOOL *stop) {
            if (obj != view && [obj isKindOfClass:[UIView class]]) {
                obj.translatesAutoresizingMaskIntoConstraints = NO;
            }
        }];
        NSDictionary* layoutMetrics = [params layoutMetrics];
        
        // horizontal layout
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|-[timerIndicatorGreenLabel]-timerIndicatorHorizontalGapMetric@timerIndicatorHorizontalGapPriority-[timerIndicatorYellowLabel]-timerIndicatorHorizontalGapMetric@timerIndicatorHorizontalGapPriority-[timerIndicatorRedLabel]->=separatorHorizontalGapMetric@separatorHorizontalGapPriority-[timerNumericDisplayLabel]-|" options:0 metrics:layoutMetrics views:viewBindings]];
        
        // width of the indicator lights
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];

        const CGFloat timeMarkWidthRatio = [params[@"timeMarkWidthRatio"] floatValue];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:view attribute:NSLayoutAttributeWidth multiplier:timeMarkWidthRatio constant:0]];
        
        // vertical layout
        // heights
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerNumericDisplayLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
        
        // Y Position
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:view attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];

        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerNumericDisplayLabel attribute:NSLayoutAttributeBaseline relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeBaseline multiplier:1 constant:0]];

        NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
        [nc addObserver:self selector:@selector(contentSizeCategoryDidChange:) name:UIContentSizeCategoryDidChangeNotification object:nil];

        [self reset];
    }
    return self;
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


-(void)prepareForReuse
{
    [super prepareForReuse];
    [self reset];
}


-(void) reset
{
    UILabel* timerIndicatorGreenLabel = self.timerIndicatorGreenLabel;
    UILabel* timerIndicatorYellowLabel = self.timerIndicatorYellowLabel;
    UILabel* timerIndicatorRedLabel = self.timerIndicatorRedLabel;
    UILabel* timerNumericDisplayLabel = self.timerNumericDisplayLabel;
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    
    timerIndicatorGreenLabel.backgroundColor = params[@"timerIndicatorDarkGreenBackgroundColor"];
    timerIndicatorYellowLabel.backgroundColor = params[@"timerIndicatorDarkYellowBackgroundColor"];
    timerIndicatorRedLabel.backgroundColor = params[@"timerIndicatorDarkRedBackgroundColor"];
    timerIndicatorGreenLabel.textColor = params[@"timerIndicatorGreenTextColor"];
    timerIndicatorYellowLabel.textColor = params[@"timerIndicatorYellowTextColor"];
    timerIndicatorRedLabel.textColor = params[@"timerIndicatorRedTextColor"];
    
    timerNumericDisplayLabel.text = @"";
    timerIndicatorGreenLabel.text = @"";
    timerIndicatorYellowLabel.text = @"";
    timerIndicatorRedLabel.text = @"";
}


+(UIFont*) labelFont
{
    return [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
}

+(CGFloat)defaultHeight
{
    return ceilf(MAX([[self labelFont] lineHeight],44));
}

-(void) contentSizeCategoryDidChange:(NSNotification*) notification
{
    UIFont* labelFont = [[self class] labelFont];
    self.timerIndicatorGreenLabel.font = labelFont;
    self.timerIndicatorYellowLabel.font = labelFont;
    self.timerIndicatorRedLabel.font = labelFont;
    self.timerNumericDisplayLabel.font = labelFont;

}



@end
