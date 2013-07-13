//
//  BSTextFieldCellIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 13-07-13.
//
//

#import "BSTextFieldCellIOS.h"

@implementation BSTextFieldCellIOS

- (id)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier
{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        // Initialization code
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        
        UITextField* textField = [UITextField new];
        textField.adjustsFontSizeToFitWidth = NO;
        UIView* view = self.contentView;
        
        [view addSubview:textField];
        self.textField = textField;

        NSDictionary* viewBindings = NSDictionaryOfVariableBindings(view,textField);
        textField.translatesAutoresizingMaskIntoConstraints = NO;
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|-[textField]-|" options:0 metrics:0 views:viewBindings]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:textField attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:view attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];
        
    }
    return self;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated
{
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}


-(void)prepareForReuse
{
    [super prepareForReuse];
    self.textField.text = @"";
}
@end
