//
//  HCIsDateCloseTo.m
//  CommonLogicTests
//
//  Created by Sasmito Adibowo on 2/7/23.
//  Copyright © 2023 Basil Salad Software. All rights reserved.
//

#import "HCIsDateCloseTo.h"

@interface HCIsDateCloseTo ()

@property (nonatomic, strong, readonly) NSDate* value;
@property (nonatomic, assign, readonly) NSTimeInterval delta;

@end

@implementation HCIsDateCloseTo


- (instancetype)initWithValue:(NSDate*)value delta:(NSTimeInterval)delta
{
    self = [super init];
    if (self)
    {
        _value = value;
        _delta = delta;
    }
    return self;
}


- (BOOL) _itemIsNotDate:(id)item
{
    return ![item isKindOfClass:[NSDate class]];
}


- (NSTimeInterval) _actualDelta:(NSDate*)item
{
    return fabs([item timeIntervalSince1970] - [self.value timeIntervalSince1970]);
}


- (BOOL)matches:(nullable id)item
{
    if ([self _itemIsNotDate:item])
        return NO;

    return [self _actualDelta:item] <= self.delta;
}


- (void)describeMismatchOf:(nullable id)item to:(nullable id <HCDescription>)mismatchDescription
{
    if ([self _itemIsNotDate:item])
        [super describeMismatchOf:item to:mismatchDescription];
    else
    {
        [[[mismatchDescription appendDescriptionOf:item]
                               appendText:@" differed by "]
                               appendDescriptionOf:@([self _actualDelta:item])];
    }
}


- (void)describeTo:(id <HCDescription>)description
{
    [[[[description appendText:@"a date value within "]
                    appendDescriptionOf:@(self.delta)]
                    appendText:@" seconds of "]
                    appendDescriptionOf:self.value];
}
@end



id HC_dateCloseTo(NSDate* value, NSTimeInterval delta)
{
    return [[HCIsDateCloseTo alloc] initWithValue:value delta:delta];
}
