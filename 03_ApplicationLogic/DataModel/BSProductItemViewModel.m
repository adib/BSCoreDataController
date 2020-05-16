//
//  BSProductViewModel.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 10/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import "BSProductItemViewModel.h"

@interface BSProductItemViewModel()


@end

@implementation BSProductItemViewModel

-(instancetype) initWithProductIdentifier:(NSString*) productIdentifier;
{
    if (self = [super init]) {
        _productIdentifier = productIdentifier;
    }
    return self;
}

@synthesize productIdentifier = _productIdentifier;

@end
