//
//  BSTimerDisplayScreenWireframe.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 27/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>

@class BSSpeechTimerDataController;

NS_ASSUME_NONNULL_BEGIN

@interface BSTimerDisplayScreenWireframe : NSObject

-(instancetype) initWithSessionIdentifier:(NSString*) sessionIdentifier;

-(UIViewController*) newInitialViewControllerWithStateRestorationActivity:(NSUserActivity* _Nullable) activity;

@property(nonatomic,readonly) NSString* sessionIdentifier;

@end

NS_ASSUME_NONNULL_END
