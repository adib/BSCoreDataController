//
//  HCIsDateCloseTo.h
//  CommonLogicTests
//
//  Created by Sasmito Adibowo on 2/7/23.
//  Copyright © 2023 Basil Salad Software. All rights reserved.
//

#import <OCHamcrest/HCBaseMatcher.h>

NS_ASSUME_NONNULL_BEGIN

@interface HCIsDateCloseTo : HCBaseMatcher


- (instancetype)initWithValue:(NSDate*)date delta:(NSTimeInterval)delta NS_DESIGNATED_INITIALIZER;

- (instancetype)init NS_UNAVAILABLE;

@end


FOUNDATION_EXPORT id HC_dateCloseTo(NSDate* value, NSTimeInterval delta);

#ifndef HC_DISABLE_SHORT_SYNTAX
/*!
 * @abstract Creates a matcher for NSDate that matches when the examined date is close to the
 * specified value, within the specified time interval delta.
 * @param value The expected value of matching dates.
 * @param delta The delta within which matches will be allowed.
 * @discussion Invokes <code>-timeIntervalSince1970</code> on the examined number to get its value.
 *
 * <b>Example</b><br />
 * <pre>assertThat(\@[NSDate date], closeTo([NSDate date], 1)</pre>
 *
 * <b>Name Clash</b><br />
 * In the event of a name clash, <code>#define HC_DISABLE_SHORT_SYNTAX</code> and use the synonym
 * HC_closeTo instead.
 */
static inline id dateCloseTo(NSDate* value, NSTimeInterval delta)
{
    return HC_dateCloseTo(value, delta);
}
#endif


NS_ASSUME_NONNULL_END
