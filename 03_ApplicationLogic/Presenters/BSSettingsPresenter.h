//
//  BSSettingsPresenter.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 10/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>

@protocol BSSettingsPresenterOutput;

NS_ASSUME_NONNULL_BEGIN

@interface BSSettingsPresenter : NSObject


-(instancetype)initWithOutput:(id<BSSettingsPresenterOutput>) output;

@end

NS_ASSUME_NONNULL_END

@protocol BSSettingsPresenterOutput


@end


