//
//  BSFeatureManager_Private.h
//  Scuttlebutt
//
//  Created by Sasmito Adibowo on 24-05-13.
//  Copyright (c) 2013 Basil Salad Software. All rights reserved.
//

#import "BSFeatureManager.h"

@interface BSFeatureManager ()

@property (nonatomic,strong,readonly) dispatch_queue_t backgroundQueue;

@property (nonatomic,strong,readonly) NSMutableSet* enabledFeatures;

-(void) feature:(NSString*) featureID setEnabled:(BOOL) enabled;
@end
