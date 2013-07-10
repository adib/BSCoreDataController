//
//  BSSpeechTimerDocumentLogic.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 07-07-13.
//
//
#if TARGET_OS_IPHONE
#import <UIKit/UIKit.h>
#else
#import <Cocoa/Cocoa.h>
#endif


@interface BSSpeechTimerDocumentLogic : NSObject

+(NSString*) storeContentName;

+(NSString*) persistentStoreName;

+(NSString*) additionalContentName;

+(NSString *)defaultPathExtension;

+(NSString *)defaultDocumentType;

-(void) prepopulateInManagedObjectContext:(NSManagedObjectContext*) objectContext;

@end
