//
//  BSSpeechTimerMemento.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 20-07-13.
//
//
#import "FoundationAdditions.h"
#import "BSSpeechTimerMemento.h"
#import "CoreDataAdditions.h"
#import "BSSpeechLog.h"
#import "BSSpeechType.h"

@interface BSSpeechTimerMemento ()


@end

@implementation BSSpeechTimerMemento {
    NSURL* _speechLogObjectURI;
    NSURL* _speechTypeObjectURI;
}

- (id)initWithCoder:(NSCoder *)decoder
{
    if (self = [super init]) {
        _speechLogObjectURI = [decoder decodeObjectForKey:@"speechLogObjectURI"];
        _speechTypeObjectURI = [decoder decodeObjectForKey:@"speechTypeObjectURI"];
		self.timerStarted = [decoder decodeBoolForKey:@"timerStarted"];
		self.lastTimeMark = [decoder decodeIntForKey:@"lastTimeMark"];
    }
    return self;
}


- (void)encodeWithCoder:(NSCoder *)encoder
{
    NSMutableArray* managedObjects = [NSMutableArray new];
    if (_speechLog) {
        [managedObjects addObject:_speechLog];
    }
    if (_speechType) {
        [managedObjects addObject:_speechType];
    }
    NSError* permanentIDError = nil;
    [self.managedObjectContext obtainPermanentIDsForObjects:managedObjects error:&permanentIDError];
    if (permanentIDError) {
        BSErrorLog(@"Error obtaining permanent ID: %@",permanentIDError);
    }
    
    if (!_speechLogObjectURI && _speechLog) {
        _speechLogObjectURI = _speechLog.objectID.URIRepresentation;
    }
    if (_speechLogObjectURI) {
        [encoder encodeObject:_speechLogObjectURI forKey:@"speechLogObjectURI"];
    }
    if (!_speechTypeObjectURI && _speechType) {
        _speechTypeObjectURI = _speechType.objectID.URIRepresentation;
    }
    if (_speechTypeObjectURI) {
        [encoder encodeObject:_speechTypeObjectURI forKey:@"speechTypeObjectURI"];
    }
	[encoder encodeBool:self.timerStarted forKey:@"timerStarted"];
	[encoder encodeInt:self.lastTimeMark forKey:@"lastTimeMark"];
}


#pragma mark Property Access

@synthesize speechLog = _speechLog;

-(BSSpeechLog *)speechLog
{
    if (!_speechLog && _speechLogObjectURI) {
        _speechLog = (BSSpeechLog*) [self.managedObjectContext managedObjectForURIRepresentation:_speechLogObjectURI error:nil];
    }
    return _speechLog;
}

-(void)setSpeechLog:(BSSpeechLog *)speechLog
{
    if (_speechLog != speechLog) {
        _speechLog = speechLog;
        _speechLogObjectURI = nil;
    }
}


@synthesize speechType = _speechType;

-(BSSpeechType *)speechType
{
    if (!_speechType && _speechTypeObjectURI) {
        _speechType = (BSSpeechType*) [self.managedObjectContext managedObjectForURIRepresentation:_speechTypeObjectURI error:nil];
    }
    return _speechType;
}


-(void)setSpeechType:(BSSpeechType *)speechType
{
    if (_speechType != speechType) {
        _speechType = speechType;
        _speechTypeObjectURI = nil;
    }
}

@end
