//
//  BSWelcomePresenter.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 17/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>

@protocol BSWelcomePresenterOutput;

NS_ASSUME_NONNULL_BEGIN

@interface BSWelcomePresenter : NSObject

@property (nonatomic, weak) id<BSWelcomePresenterOutput> output;

@end


@protocol BSWelcomePresenterOutput


@end

NS_ASSUME_NONNULL_END
