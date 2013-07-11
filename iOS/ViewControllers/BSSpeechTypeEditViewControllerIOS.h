//
//  BSSpeechTypeEditViewControllerIOS.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 11-07-13.
//
//

#import <UIKit/UIKit.h>

@class BSSpeechType;

@interface BSSpeechTypeEditViewControllerIOS : UITableViewController

@property (nonatomic,strong) BSSpeechType* speechType;

+(instancetype) new;
@end
