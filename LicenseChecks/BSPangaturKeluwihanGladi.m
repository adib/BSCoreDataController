//
//  BSPangaturKeluwihanGladi.h
//  Scuttlebutt
//
//  Created by Sasmito Adibowo on 02-05-14.
//  Copyright (c) 2014 Basil Salad Software. All rights reserved.
//
#import <Foundation/Foundation.h>
#import "FoundationAdditions.h"


#include "BSPangaturKeluwihan.m"

void BSFMStartupVerify(NSArray* allOptionalFeatureIdentifiers)
{
    
}


void BSFMValidateFeature(NSString* featureID,BSFMPurchaseInteractionOption interactionOption, id<BSFMUserInteractionContextProvider> contextProvider, void(^completionHandler)(BOOL enabled) )
{
    dispatch_async(dispatch_get_main_queue(), ^{
        if (completionHandler) {
            completionHandler(YES);
        }
    });
}
