//
//  BSSpeechConfigViewControllerIOS.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 05-07-13.
//
//

#import <UIKit/UIKit.h>
// ---
@class BSSpeechConfigLogic;
//---
@interface BSSpeechConfigViewControllerIOS : UITableViewController

@property (nonatomic,strong) NSMutableArray* speechTypes;

@property (nonatomic,weak) BSSpeechConfigLogic* speechConfigLogic;

@end
