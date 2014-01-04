//
//  BSSpeechConfigViewControllerIOS.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 05-07-13.
//
//

#import <UIKit/UIKit.h>
#import "BSBannerHostingTableViewController.h"
// ---
@class BSSpeechConfigLogic;
//---
@interface BSSpeechConfigViewControllerIOS : BSBannerHostingTableViewController

@property (nonatomic,strong) NSMutableArray* speechTypes;

@property (nonatomic,weak) BSSpeechConfigLogic* speechConfigLogic;

@end
