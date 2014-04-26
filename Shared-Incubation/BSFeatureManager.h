//
//  BSFeatureManager.h
//  Scuttlebutt
//
//  Created by Sasmito Adibowo on 24-05-13.
//  Copyright (c) 2013 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>

typedef enum {
    BSPurchaseInteractionOptionNone,
    BSPurchaseInteractionOptionPurchaseWithoutPrompt,
    BSPurchaseInteractionOptionPromptToPurchase
} BSPurchaseInteractionOption;

@interface BSFeatureManager : NSObject

+(void) setDefaultInstance:(BSFeatureManager*) instance;

+(BSFeatureManager*) defaultInstance;


-(void) validateFeature:(NSString*) featureID purchaseInteractionOption:(BSPurchaseInteractionOption) option completionHandler:(void(^)(BOOL featureValid)) completionHandler;


-(void) startupVerifyStart;

-(BOOL) hasOptionalFeatures;

@property (nonatomic,copy) NSArray* allOptionalFeatureIdentifiers;

-(void) restorePurchases;


@end

// ---

extern NSString* const BSFeatureManagerErrorDomain;

enum {
    BSFeatureManagerErrorNone,
    BSFeatureManagerErrorFeatureUnavailable
};

extern NSString* const BSAppStoreReceiptsFolderName;

extern NSString* const BSFeatureValidationNotification;
extern NSString* const BSFeatureIDKey;
extern NSString* const BSFeatureValidKey;

