//
//  BSPangaturKeluwihan.m
//  Scuttlebutt
//
//  Created by Sasmito Adibowo on 29-04-14.
//  Copyright (c) 2014 Basil Salad Software. All rights reserved.
//
// Don't use this file as a compilation unit but include it in the App Store or Pro's compilation unit.
//
//
#import "FoundationAdditions.h"
#import "FoundationAdditionsMacros.h"
#import "BSPangaturKeluwihan.h"




// ---

// -- the following are internal functions for the feature manager.

/**
 Returns the feature manager's background queue.
 This is a serial queue to be used to synchronize the
 modification of the feature manager's internal data structures.
 */
static dispatch_queue_t BSFMGetBackgroundQueue();


/**
 Returns the mutable set of currently enabled features.
 */
static NSMutableSet* BSFMGetEnabledFeatures();

// ---

#pragma mark Inline Functions


/**
 Enables or disables the feature.
 */
static inline void BSFMEnableFeature(NSString* featureID,BOOL enabled)
{
    NSMutableSet* enabledFeatures = BSFMGetEnabledFeatures();
    BOOL alreadyEnabled = [enabledFeatures containsObject:featureID];
    if (alreadyEnabled == enabled) {
        return; // no status change.
    }
    if (enabled) {
        [enabledFeatures addObject:featureID];
    } else {
        [enabledFeatures removeObject:featureID];
    }
    NSDictionary* userInfo = @{
                               BSFMFeatureIDKey: featureID,
                               BSFMFeatureEnabledKey: NSBOOL(enabled)
                               };
    NSNotification* notification = [NSNotification notificationWithName:BSFMFeatureValidationNotification object:[NSNull null] userInfo:userInfo];
    dispatch_async(dispatch_get_main_queue(), ^{
        [[NSNotificationCenter defaultCenter] postNotification:notification];
    });
}


#pragma mark Constants

NSString* const BSFMFeatureValidationNotification = @"BSWartaKeluwihanSaged";

NSString* const BSFMFeatureIDKey = @"BSKunciNamiKeluwihan";

NSString* const BSFMFeatureEnabledKey = @"BSKunciSaged";

NSString* const BSFMBasicLicenseProductID = @"A_GlvM48RuWMfjs-g9wOMw";


#pragma mark Static internal functions

static dispatch_queue_t BSFMGetBackgroundQueue()
{
    static dispatch_queue_t queue;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        queue = dispatch_queue_create(NULL, DISPATCH_QUEUE_SERIAL);
    });
    return queue;
}

static NSMutableSet* BSFMGetEnabledFeatures()
{
    static NSMutableSet* set;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        set = [NSMutableSet new];
    });
    return set;
}



