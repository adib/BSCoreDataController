//
//  BSSettingsViewControllerIOS.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 05-07-13.
//
//

#import <UIKit/UIKit.h>

@protocol BSSettingsLogicAnalytics;
@class BSSettingsPresenter;

NS_ASSUME_NONNULL_BEGIN

@interface BSSettingsViewControllerIOS : UITableViewController

@property (nonatomic, strong, nullable) id<BSSettingsLogicAnalytics> analytics;

@property (nonatomic, strong) BSSettingsPresenter* presenter;

@end

NS_ASSUME_NONNULL_END

