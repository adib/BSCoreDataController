//
//  RouterSupport.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 26/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import "RouterSupport.h"


#if TARGET_OS_IPHONE

@implementation UIViewController(BSPresentationController)

- (void) presentController:(id<BSPresentationController>)viewControllerToPresent animated: (BOOL)flag completion:(void (^ _Nullable)(void))completion
{
    if ([viewControllerToPresent isKindOfClass:[UIViewController class]]) {
        [self presentViewController:(UIViewController*)viewControllerToPresent animated:flag completion:completion];
    }
    // TODO: other contexts?
}

- (void)dismissControllerAnimated: (BOOL)flag completion: (void (^ __nullable)(void))completion;
{
    [self dismissViewControllerAnimated:flag completion:completion];
}


@end

#endif
