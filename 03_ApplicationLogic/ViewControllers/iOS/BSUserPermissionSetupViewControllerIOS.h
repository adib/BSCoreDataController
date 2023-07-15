//
//  BSNotificationSetupViewControllerIOS.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 17/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <UIKit/UIKit.h>

@class BSUserPermissionSetupPresenter;

NS_ASSUME_NONNULL_BEGIN

@interface BSUserPermissionSetupViewControllerIOS : UITableViewController

@property (nonatomic, strong) BSUserPermissionSetupPresenter* presenter;

@property (nonatomic, strong) IBOutlet UIBarButtonItem* doneButton;

@end

NS_ASSUME_NONNULL_END
