//
//  BSSimpleOratorIdentity.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 26/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import "BSSimpleOratorIdentity.h"

@interface BSSimpleOratorIdentity()

@end

@implementation BSSimpleOratorIdentity

-(instancetype) initWithOratorName:(NSString* _Nullable) name unifiedContactIdentifier:(NSString* _Nullable) contactIdentifier;
{
    if (self = [super init]) {
        _oratorName = name;
        _unifiedContactIdentifier = contactIdentifier;
    }
    return self;
}

@synthesize oratorName = _oratorName;

@synthesize unifiedContactIdentifier = _unifiedContactIdentifier;

@end
