//
//  BSTextFieldCellIOS.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 13-07-13.
//
//

#import <UIKit/UIKit.h>

@interface BSTextFieldCellIOS : UITableViewCell
    @property (nonatomic,weak) UITextField* textField;

+(CGFloat) defaultHeight;
@end
