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

@implementation BSSpeechTypeCellViewIOS {

}

- (id)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier
{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
		BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        UIView* view = self.contentView;
        //view.backgroundColor = params[@"defaultBackgroundColor"];

		// Create subviews
		UILabel* speechTypeLabel = [UILabel new];
		
		UILabel* greenTimeLabel = [UILabel new];
		UILabel* yellowTimeLabel = [UILabel new];
		UILabel* redTimeLabel = [UILabel new];
        
        self.speechTypeLabel = speechTypeLabel;
        self.greenTimeLabel = greenTimeLabel;
        self.yellowTimeLabel = yellowTimeLabel;
        self.redTimeLabel = redTimeLabel;
		
		// Configure subviews
		speechTypeLabel.contentMode = UIViewContentModeScaleAspectFit;
		greenTimeLabel.contentMode = UIViewContentModeScaleAspectFit;
		yellowTimeLabel.contentMode = UIViewContentModeScaleAspectFit;
		redTimeLabel.contentMode = UIViewContentModeScaleAspectFit;
        
        greenTimeLabel.textAlignment = NSTextAlignmentCenter;
        yellowTimeLabel.textAlignment = NSTextAlignmentCenter;
        redTimeLabel.textAlignment = NSTextAlignmentCenter;
        
        greenTimeLabel.backgroundColor = params[@"timerIndicatorGreenBackgroundColor"];
        yellowTimeLabel.backgroundColor = params[@"timerIndicatorYellowBackgroundColor"];
        redTimeLabel.backgroundColor = params[@"timerIndicatorRedBackgroundColor"];
        
        greenTimeLabel.textColor = params[@"timerIndicatorGreenTextColor"];
        yellowTimeLabel.textColor = params[@"timerIndicatorYellowTextColor"];
        redTimeLabel.textColor = params[@"timerIndicatorRedTextColor"];
		
		speechTypeLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline];
        UIFont* timeFont = [UIFont preferredFontForTextStyle:UIFontTextStyleCaption1];
        greenTimeLabel.font = timeFont;
        yellowTimeLabel.font = timeFont;
        redTimeLabel.font = timeFont;
		//speechTypeLabel.backgroundColor = [UIColor blueColor];
        
        CGFloat timeLabelRadius = [params[@"timerIndicatorCellRoundedRectRadius"] floatValue];
        greenTimeLabel.layer.cornerRadius = timeLabelRadius;
        yellowTimeLabel.layer.cornerRadius = timeLabelRadius;
        redTimeLabel.layer.cornerRadius = timeLabelRadius;
        
		speechTypeLabel.baselineAdjustment = UIBaselineAdjustmentAlignBaselines;
		greenTimeLabel.baselineAdjustment = UIBaselineAdjustmentAlignCenters;
		yellowTimeLabel.baselineAdjustment = UIBaselineAdjustmentAlignCenters;
		redTimeLabel.baselineAdjustment = UIBaselineAdjustmentAlignCenters;
        
		speechTypeLabel.adjustsFontSizeToFitWidth = YES;
		greenTimeLabel.adjustsFontSizeToFitWidth = YES;
		yellowTimeLabel.adjustsFontSizeToFitWidth = YES;
		redTimeLabel.adjustsFontSizeToFitWidth = YES;
		
		speechTypeLabel.text = NSLocalizedString(@"Speech Type",@"Speech Type label default text");
        
		greenTimeLabel.text = @"00:00 mins";
		yellowTimeLabel.text = @"00:00 mins";
		redTimeLabel.text = @"00:00 mins";
		
		// populate subviews
		[view addSubview:speechTypeLabel];
		[view addSubview:greenTimeLabel];
		[view addSubview:yellowTimeLabel];
		[view addSubview:redTimeLabel];
        
        [self setupConstraints];
    }
    return self;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated
{
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}


-(void) populateFromTimerModel:(BSSpeechTimerModel*) timerModel
{
    self.speechTypeLabel.text = timerModel.speechTypeName;
    self.greenTimeLabel.text = timerModel.timeMarkGreenLabel;
    self.yellowTimeLabel.text = timerModel.timeMarkYellowLabel;
    self.redTimeLabel.text = timerModel.timeMarkRedLabel;
}

-(void) setupConstraints
{
    UIView* view = self.contentView;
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
    
    const CGFloat timeLabelHeightRatio = [params[@"timeLabelHeightRatio"] floatValue];
    
    // horizontal layout
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|-[speechTypeLabel]-|" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|-[greenTimeLabel]-[yellowTimeLabel]-[redTimeLabel]-|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    [view addConstraint:[NSLayoutConstraint constraintWithItem:yellowTimeLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:greenTimeLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:redTimeLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:greenTimeLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    
    
    // vertical layout
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[speechTypeLabel]-defaultVerticalGapMetric@defaultVerticalGapPriority-[greenTimeLabel]-defaultVerticalGapMetric@defaultVerticalGapPriority-|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    [view addConstraint:[NSLayoutConstraint constraintWithItem:greenTimeLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:view attribute:NSLayoutAttributeHeight multiplier:timeLabelHeightRatio constant:0]];
    
    [view addConstraint:[NSLayoutConstraint constraintWithItem:yellowTimeLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:greenTimeLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:redTimeLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:greenTimeLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    
    [view addConstraint:[NSLayoutConstraint constraintWithItem:yellowTimeLabel attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:greenTimeLabel attribute:NSLayoutAttributeBottom multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:redTimeLabel attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:greenTimeLabel attribute:NSLayoutAttributeBottom multiplier:1 constant:0]];

}

@end
