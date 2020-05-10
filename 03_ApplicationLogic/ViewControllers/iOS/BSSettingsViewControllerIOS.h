//
//  BSSettingsViewControllerIOS.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 05-07-13.
//
//

#import <UIKit/UIKit.h>

@protocol BSSettingsLogicAnalytics;

@interface BSSettingsViewControllerIOS : UITableViewController

@property (nonatomic, strong, nullable) id<BSSettingsLogicAnalytics> analytics;

@end
