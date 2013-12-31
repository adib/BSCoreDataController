//
//  BSFeatureManager.m
//  Scuttlebutt
//
//  Created by Sasmito Adibowo on 24-05-13.
//  Copyright (c) 2013 Basil Salad Software. All rights reserved.
//

#import "FoundationAdditionsMacros.h"
#import "FoundationAdditions.h"
#import "BSFeatureManager_Private.h"


#import "BSFeatureManager.h"

// ---

NSString* const BSAppStoreReceiptsFolderName = @"App Store Receipts";

// ---

NSString* const BSFeatureManagerErrorDomain = @"BSFeatureManagerErrorDomain";

// ---

@implementation BSFeatureManager {
    NSCondition* _startupVerifyCondition;
}



#pragma mark Strategy Methods

-(void) validateFeature:(NSString*) featureID purchaseInteractionOption:(BSPurchaseInteractionOption)userInteractionPermitted completionHandler:(void(^)(BOOL featureValid)) completionHandler;
{
    BSDebugLog(@"Class %@ should implement method.",[self class]);
    completionHandler(NO);
}


-(BOOL) hasOptionalFeatures
{
    return NO;
}


-(void) restorePurchases
{
    BSDebugLog(@"Class %@ should implement method.",[self class]);
}


#pragma mark Startup Verification Methods

-(void) startupVerifyStart
{
    @synchronized(self) {
        if (_startupVerifyCondition) {
            BSDebugLog(@"Verification already started.");
            return;
        }
        NSCondition* startupVerifyCondition = [NSCondition new];
        startupVerifyCondition.name = @"Startup Verification";
        _startupVerifyCondition = startupVerifyCondition;
    }
}


-(void)startupVerifyWait
{
    NSCondition* startupVerifyCondition;
    @synchronized(self) {
        startupVerifyCondition = _startupVerifyCondition;
    }
    
    if (startupVerifyCondition) {
        [startupVerifyCondition lock];
            while (_startupVerifyCondition) {
                [startupVerifyCondition wait];
            }
        [startupVerifyCondition unlock];
    }
}

-(void) startupVerifyDone
{
    NSCondition* startupVerifyCondition;
    @synchronized(self) {
        startupVerifyCondition = _startupVerifyCondition;
        if (!startupVerifyCondition) {
            BSDebugLog(@"Startup verification already completed.");
            return;
        }
        _startupVerifyCondition = nil;
    }
    [startupVerifyCondition broadcast];
}

#pragma mark Singleton Management


BSFeatureManager* BSFeatureManagerDefaultInstance = nil;

+(BSFeatureManager *)defaultInstance
{
    return BSFeatureManagerDefaultInstance;
}


+(void)setDefaultInstance:(BSFeatureManager *)instance
{
    @synchronized(self) {
        if(!BSFeatureManagerDefaultInstance) {
            BSFeatureManagerDefaultInstance = instance;
        } else {
            BSErrorLog(@"Feature manager already set to class: %@",[BSFeatureManagerDefaultInstance class]);
        }
    }
}

#pragma mark Property Access

@synthesize enabledFeatures = _enabledFeatures;

-(NSMutableSet *)enabledFeatures
{
    if (!_enabledFeatures) {
        _enabledFeatures = [NSMutableSet new];
    }
    return _enabledFeatures;
}

@end
