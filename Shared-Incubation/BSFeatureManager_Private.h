//
//  BSFeatureManager_Private.h
//  Scuttlebutt
//
//  Created by Sasmito Adibowo on 24-05-13.
//  Copyright (c) 2013 Basil Salad Software. All rights reserved.
//

#import "BSFeatureManager.h"

@interface BSFeatureManager ()

-(void) startupVerifyWait;
-(void) startupVerifyDone;


@property (nonatomic,strong,readonly) NSMutableSet* enabledFeatures;

@end
