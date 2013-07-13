//
//  BSTimerPickerCellIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 13-07-13.
//
//
#import "FoundationAdditions.h"
#import "BSTimerPickerViewIOS.h"
#import "BSTimerPickerCellIOS.h"

@implementation BSTimerPickerCellIOS

- (id)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier
{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        // Initialization code
        BSTimerPickerViewIOS* timerPickerView = [BSTimerPickerViewIOS new];
        UIView* view = self.contentView;
        
        timerPickerView.translatesAutoresizingMaskIntoConstraints = NO;
        [view addSubview:timerPickerView];
        //view.backgroundColor = [UIColor blueColor];
        //timerPickerView.backgroundColor = [UIColor greenColor];
        self.timerPickerView = timerPickerView;
        
        NSDictionary* viewBindings = NSDictionaryOfVariableBindings(view,timerPickerView);
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timerPickerView]|" options:0 metrics:0 views:viewBindings]];
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[timerPickerView]|" options:0 metrics:0 views:viewBindings]];
    }
    return self;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated
{
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
