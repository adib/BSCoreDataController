//
//  BSSpeechTimerLogicTestContactAccessor.m
//  CommonLogicTests
//
//  Created by Sasmito Adibowo on 17/6/23.
//  Copyright © 2023 Basil Salad Software. All rights reserved.
//

#import "BSSpeechTimerLogicTestContactAccessor.h"

@interface BSSpeechTimerLogicTestContactAccessor ()

@property (nonatomic,strong, readonly) NSMutableDictionary<NSString*, NSMutableSet<NSString*>*>* emailMap;

@end

@implementation BSSpeechTimerLogicTestContactAccessor

-(instancetype) init
{
    if(self = [super init]) {
        _emailMap = [NSMutableDictionary new];
    }
    return self;
}

- (void)addEmail:(nonnull NSString *)email forUnifiedContactIdentifier:(nonnull NSString *)contactIdentifier
{
    NSMutableSet<NSString*>* emailSet = [self.emailMap objectForKey:contactIdentifier];
    if(!emailSet) {
        emailSet = [NSMutableSet new];
        [self.emailMap setObject:emailSet forKey:contactIdentifier];
    }
    [emailSet addObject:email];
}


#pragma mark - BSSpeechTimerLogicContactAccessor

- (NSSet<NSString *> * _Nullable)lookupEmailFromUnifiedContactIdentifier:(NSString * _Nullable)contactIdentifier
{
    return [self.emailMap objectForKey:contactIdentifier];
}

@end
