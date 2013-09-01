//
//  BSSpeechTimerDocumentIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 07-07-13.
//
//

#import "BSSpeechTimerDocumentIOS.h"

#import "BSSpeechTimerDocumentLogic.h"

@interface BSSpeechTimerDocumentIOS ()

@property(strong,readonly) BSSpeechTimerDocumentLogic* documentLogic;

@end
@implementation BSSpeechTimerDocumentIOS

+(NSString *)persistentStoreName
{
    return [BSSpeechTimerDocumentLogic persistentStoreName];
}


-(void) prepopulate
{
    [self.documentLogic prepopulateInManagedObjectContext:self.managedObjectContext];
}

#pragma mark Property Access

@synthesize documentLogic = _documentLogic;

-(BSSpeechTimerDocumentLogic *)documentLogic
{
    @synchronized(self) {
        if (!_documentLogic) {
            _documentLogic = [BSSpeechTimerDocumentLogic new];
        }
        return _documentLogic;
    }
}


@end
