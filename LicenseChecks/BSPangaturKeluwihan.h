//
//  BSPangaturKeluwihan.h
//  Scuttlebutt
//
//  Created by Sasmito Adibowo on 29-04-14.
//  Copyright (c) 2014 Basil Salad Software. All rights reserved.
//
#ifndef Scuttlebutt_BSPangaturKeluwihan_h
#define Scuttlebutt_BSPangaturKeluwihan_h

#import <Foundation/Foundation.h>
#import "FoundationAdditionsMacros.h"

#import "BSPangaturKeluwihan_Translations.h"
#ifdef __cplusplus
extern "C" {
#endif
NS_ASSUME_NONNULL_BEGIN

@protocol BSFMUserInteractionContextProvider

#if TARGET_OS_IPHONE

-(UIWindowScene* _Nullable) sceneInvokingFeatureValidation API_AVAILABLE(ios(13.0));
#endif // TARGET_OS_IPHONE


@end


    
/**
 Purchase interaction options.
 */
typedef enum {
    // null option
    BSFMPurchaseInteractionOptionNone,
    // Purchase without prompt
    BSFMPurchaseInteractionOptionPurchaseImmediate,
    // Show prompt to purchase
    BSFMPurchaseInteractionOptionPromptToPurchase,
} BSFMPurchaseInteractionOption;


/**
 Validate Feature. This needs to be implemented by the specific AppStore or Aquatic Prime feature validation modules.
 @param featureID the feature identifier.
 @param interactionOption what to do if the feature is not present.
 @param completionHandler will be called after the feature check is completed.
*/
extern void BSFMValidateFeature(NSString* featureID,BSFMPurchaseInteractionOption interactionOption, _Nullable id<BSFMUserInteractionContextProvider> contextProvider, void(^completionHandler)(BOOL enabled) );
    
/**
 Startup Validation. 
 @param featureID a list of all known optional feature identifiers.
 */
extern void BSFMStartupVerify(NSArray* allOptionalFeatureIDs);

/** 
 Feature validation notification.
*/
extern NSString* const BSFMFeatureValidationNotification;
    
/**
 Feature ID key in the feature validation noficiation user info dictionary.
 */
extern NSString* const BSFMFeatureIDKey;

/**
 Whether the feature was enabled or not, BOOL.
 */
extern NSString* const BSFMFeatureEnabledKey;

/**
 Basic license.
*/
extern NSString* const BSFMBasicLicenseProductID;

NS_ASSUME_NONNULL_END
    
#ifdef __cplusplus
} // extern "C"
#endif


#endif // Scuttlebutt_BSPangaturKeluwihan_h
