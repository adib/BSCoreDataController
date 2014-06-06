//
//  NSColor+AppKitAdditions.h
//  Scuttlebutt
//
//  Created by Sasmito Adibowo on 09-07-12.
//  Copyright (c) 2012 Basil Salad Software. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@interface NSColor (AppKitAdditions)

@end

extern NSString* const BSAppStoreReceiptsFolderName;


/**
 "Dive" into represented object wrappers until the sought class is found.
 
 Useful for getting the represented objects of NSCell or NSTreeNode. 
 */
id BSDiveRepresentedObject(id objectWrapper,Class soughtClass);

/**
 Calls BSDiveRepresentedObject for each object in the array and return the result.
 */
NSMutableArray* BSDiveRepresentedObjectArray(NSArray* objectWrappers,Class soughtClass);

NSString* BSSetupApplicationSupportFolder(NSError* __autoreleasing* errorReturn);

NSString* BSStringFromSaveOperationType(NSSaveOperationType saveOperationType);


@interface  NSViewController (AppKitAdditions)

-(void) showModalError:(NSError*) error;


- (void) errorModalAlertDidEnd:(NSAlert *)alert returnCode:(NSInteger)returnCode contextInfo:(void *)contextInfo;

@end

@interface NSView (AppKitAdditions)


/**
 Recursively call a block into this view's subviews.
 @param recurseBlock the recursive block – return NO from this block to stop processing
 */
-(void) recurseSubviewsWithBlock:(BOOL (^)(NSView* subview)) recurseBlock;

@end


// --

@interface NSOutlineView (AppKitAdditions)

-(id) selectedItem;

@end

// ---

@interface NSAlert (AppKitAdditions)


@end

@interface NSWindow (AppKitAdditions)

- (BOOL)endEditing;

-(void) snapToMouseLocation;


@end

@interface NSWindowController (AppKitAdditions)

-(NSManagedObjectContext*) managedObjectContext;

@end

void BSRectSnapWithin(NSRect *myFrame_p,NSRect constraintsFrame);

@interface NSScreen(FoundationAdditions)

+(NSScreen*) largestScreen;

@end

