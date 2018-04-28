//
//  FoundationAdditions.h
//  Resonate
//
//  Created by Sasmito Adibowo on 16-11-11.
//  Copyright (c) 2011 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "SynthesizeSingleton.h"
#import "FoundationAdditionsMacros.h"

// ---
extern NSString* const BSErrorImageIconKey;
extern NSString* const BSDocumentKey;
// ---

DECLARE_SIMPLE_SINGLETON_FOR_CLASS(NSOperationQueue)

@interface NSObject (FoundationAdditions)

-(NSComparisonResult) compare:(id) other withSortDescriptors:(NSArray*) sortDescriptors;

@end

@interface  NSOperationQueue (FoundationAdditions)

+(NSOperationQueue*) callbackQueue;
- (void)performBlock:(void (^)(void))block;


@end

// ---

void BSRunBlockInMainThreadAndWait(void (^block)(void));


// ---

@interface  NSArray (FoundationAdditions)
-(id) objectAtCheckedIndex:(NSUInteger) index;

@end

@interface  NSMutableArray (FoundationAdditions)

-(void) setObject:(id) object atCheckedIndex:(NSUInteger) index;

@end



@interface NSMutableArray (Queueing)
- (void)enqueue:(id)object;
- (id)dequeue;
@end



@interface NSSet (FoundationAdditions)

-(id) deepMutableCopy;

@end


@interface NSMutableDictionary (FoundationAdditions)


/**
 Copies a dictionary's value from another dictionary
 */
-(void) copyValueFrom:(NSDictionary*) other forKey:(NSString*) key;


/**
 The default implementation of setObject:forKey: will throw an exception
 if the object is nil.  This method will simply ignores nil objects.
 
 */
- (void)setObjectIfNotNil:(id)anObject forKey:(id)aKey;

@end



@interface NSDictionary (FoundationAdditions)

//-(NSString*) asURLEncodedString;
-(id) deepMutableCopy;


@end

@interface NSData (FoundationAdditions)
    -(NSString*) hexString;
@end

@interface NSString (FoundationAdditions)

//+(NSString*)stringWithMachineSerialNumber;

-(NSString*) stringByDeletingIllegalFileNameCharacters;

-(NSData*) hashUsingSHA224;
-(NSData*) hashUsingSHA256;

@end


@interface NSCharacterSet (FoundationAdditions)

+(NSCharacterSet*) illegalFileNameCharacterSet;

@end

NSIndexSet* BSIndexSetForMergingSortedArrays(NSArray* source, NSArray* destination, NSArray* sortDescriptors);

/**
 Finds the lowest common ancestor of two nodes
 @param node1 the first node
 @param node2 the second node
 @param block to return a node's parent.
 */
id BSLowestCommonAncestor(id node1, id node2, id (^parentOf)(id node));

NSAttributedString* BSNotNilAttributedString(NSAttributedString* str);

// ---
#if !TARGET_OS_IPHONE

NSData* BSGetMACAddress(void);
#endif


@interface NSLocale (FoundationAdditions)

+(NSString*) timeComponentSeparator;

@end

// ---

@protocol BSAppDelegate <NSObject>

-(NSString*) appDisplayName;

-(NSString*) appProductURLString;

-(IBAction) showAppPurchaseScreen:(id)sender;
-(IBAction) showAppFeedbackScreen:(id)sender;


@end

static inline id<BSAppDelegate> BSGetAppDelegate()
{
#if TARGET_OS_IPHONE
    id<BSAppDelegate> appDelegate = (id<BSAppDelegate>)[UIApplication sharedApplication].delegate;
#else
    id<BSAppDelegate> appDelegate = (id<BSAppDelegate>)[NSApplication sharedApplication].delegate;
#endif
    return appDelegate;
}

// ---

NSString* BSTrackingURLString(NSString* baseString, NSString* term);

