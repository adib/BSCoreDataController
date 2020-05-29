//
//  BSWelcomeViewControllerIOS.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 17/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <UIKit/UIKit.h>

@class BSWelcomePresenter;

NS_ASSUME_NONNULL_BEGIN

@interface BSWelcomeViewControllerIOS : UIViewController

@property (nonatomic, strong) BSWelcomePresenter* presenter;
@end

NS_ASSUME_NONNULL_END
