//
//  BSSettingsLogic.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 3/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN


@protocol BSSettingsLogicAnalytics

-(void) recordInAppPurchaseAttemptWithProductID:(NSString*) productID;

-(void) recordInAppPurchaseAttemptWithProductID:(NSString*) productID validated:(BOOL) validated;

-(void) recordDisplayTips;

-(void) recordDisplayMobileStore;

@end

NS_ASSUME_NONNULL_END
