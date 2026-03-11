//
//  MOCrashContainers.m
//  MOCrash
//
//  Created by MOiMac on 2021/7/27.
//

#import "MOCrashContainers.h"
#import "MOCrashFunctions.h"
#import "MOCrashError.h"

MOCrashErrorHandler _Nullable _containerErrorHandler;
//错误信息统一处理
/*
 NSArray *callStackSymbolsArr = [NSThread callStackSymbols];\
 MOCrashErrorCallStackSymbols:callStackSymbolsArr
 */
#define MOCrash_Container_ErrorHandler(errorType,errorInfo)\
NSArray *callStackSymbolsArr = [NSThread callStackSymbols];\
MOCrashError *crashError = [MOCrashError errorWithType:MOCrashErrorTypeContainers infos:@{\
errorType:errorInfo,\
MOCrashErrorCallStackSymbols:callStackSymbolsArr\
}];\
if (_containerErrorHandler) {\
_containerErrorHandler(crashError);\
}

//#define MOCrash_Container_ErrorHandler(errorType,errorInfo)\
//MOCrashError *MOCrashError = [MOCrashError MOCrashErrorWithType:MOCrashErrorTypeContainers infos:@{\
//errorType:errorInfo\
//}];\
//if (_containerErrorHandler) {\
//_containerErrorHandler(MOCrashError);\
//}

//不可变数组越界
#define MOCrash_Array_BeyondBounds_ErrorHandler(ArrayType,ArrayMethod,Index)\
NSString *errorInfo = [NSString stringWithFormat:@"*** -[%@ %@]: index %ld beyond bounds [0 .. %ld]",ArrayType,ArrayMethod,Index,(unsigned long)self.count];\
MOCrash_Container_ErrorHandler(MOCrashErrorArray_Beyond,errorInfo)

//可变数组越界
#define MOCrash_ArrayM_BeyondBounds_ErrorHandler(ErrorInfo)\
MOCrash_Container_ErrorHandler(MOCrashErrorArray_Beyond,ErrorInfo)

//可变数组插入Nil元素
#define MOCrash_ArrayM_NilObject_ErrorHandler(ErrorInfo)\
MOCrash_Container_ErrorHandler(MOCrashErrorArray_NilObject,ErrorInfo)

//不可变字典key或者value为Nil
#define MOCrash_Dictionary_ErrorHandler(ErrorInfo)\
MOCrash_Container_ErrorHandler(MOCrashErrorDictionary_NilKey,ErrorInfo)

//可变字典key或者value为Nil
#define MOCrash_DictionaryM_ErrorHandler(ErrorInfo)\
MOCrash_Container_ErrorHandler(MOCrashErrorDictionary_NilKey,ErrorInfo)

//#define MOCrash_String_ErrorHandler(ErrorInfo)\



#pragma mark -
#pragma mark - NSArray (MOCrash)
@interface NSArray (MOCrash)

@end

@implementation NSArray (MOCrash)
// NSArray/__NSArrayI/__NSSingleObjectArrayI/__NSArray0
//objectsAtIndexes:
+ (instancetype)MOCrash_ArrayWithObjects:(id  _Nonnull const [])objects count:(NSUInteger)cnt {
    
    if (!objects && cnt) {
        NSString *errorInfo = [NSString stringWithFormat:@"*** -[__NSPlaceholderArray initWithObjects:count:]: attempt to insert nil object from objects[%d]",cnt];
        MOCrash_Container_ErrorHandler(MOCrashErrorArray_NilObject, errorInfo);
        return nil;
    }
    NSUInteger index = 0;
    id _Nonnull objectsNew[cnt];
    for (int i = 0; i<cnt; i++) {
        if (objects[i]) {
            objectsNew[index] = objects[i];
            index++;
        }else{
            //记录错误
            NSString *errorInfo = [NSString stringWithFormat:@"*** -[__NSPlaceholderArray ArrayWithObjects:count:]: attempt to insert nil object from objects[%d]",i];
            MOCrash_Container_ErrorHandler(MOCrashErrorArray_NilObject, errorInfo);
        }
    }
    return [self MOCrash_ArrayWithObjects:objectsNew count:index];
}

- (instancetype)MOCrash_initWithObjects:(id  _Nonnull const [])objects count:(NSUInteger)cnt
{
    
    if (!objects && cnt) {
        NSString *errorInfo = [NSString stringWithFormat:@"*** -[__NSPlaceholderArray initWithObjects:count:]: attempt to insert nil object from objects[%d]",cnt];
        MOCrash_Container_ErrorHandler(MOCrashErrorArray_NilObject, errorInfo);
        return nil;
    }
    
     id safeObjects[cnt];
     NSUInteger j = 0;
     for (NSUInteger i = 0; i < cnt; i++) {
          id obj = objects[i];
          if (!obj) {
              NSString *errorInfo = [NSString stringWithFormat:@"*** -[__NSPlaceholderArray initWithObjects:count:]: attempt to insert nil object from objects[%d]",i];
              MOCrash_Container_ErrorHandler(MOCrashErrorArray_NilObject, errorInfo);
               continue;
          }
          safeObjects[j] = obj;
          j++;
     }
     return [self MOCrash_initWithObjects:safeObjects count:j];
}


//objectAtIndexedSubscript
- (id)MOCrash_objectAtIndexedSubscript:(NSUInteger)idx{
    if (idx >= self.count) {
        //记录错误
        NSString *errorInfo = [NSString stringWithFormat:@"*** -[__NSArrayI objectAtIndexedSubscript:]: index %ld beyond bounds [0 .. %ld]'",(unsigned long)idx,(unsigned long)self.count];
        MOCrash_Container_ErrorHandler(MOCrashErrorArray_Beyond, errorInfo);
        return nil;
    }
    return [self MOCrash_objectAtIndexedSubscript:idx];
}

//objectAtIndex:
- (id)MOCrash__NSArrayIObjectAtIndex:(NSUInteger)index{
    if (index >= self.count) {
        MOCrash_Array_BeyondBounds_ErrorHandler(@"__NSArrayI",NSStringFromSelector(_cmd),(unsigned long)index);
        return nil;
    }
    return [self MOCrash__NSArrayIObjectAtIndex:index];
}

- (id)MOCrash__NSSingleObjectArrayIObjectAtIndex:(NSUInteger)index{
    if (index >= self.count) {
        MOCrash_Array_BeyondBounds_ErrorHandler(@"__NSSingleObject",NSStringFromSelector(_cmd),(unsigned long)index);
        return nil;
    }
    return [self MOCrash__NSSingleObjectArrayIObjectAtIndex:index];
}

- (id)MOCrash__NSArray0ObjectAtIndex:(NSUInteger)index{
    if (index >= self.count) {
        MOCrash_Array_BeyondBounds_ErrorHandler(@"__NSArray0",NSStringFromSelector(_cmd),(unsigned long)index);
        return nil;
    }
    return [self MOCrash__NSArray0ObjectAtIndex:index];
}

@end


#pragma mark - NSMutableArray (MOCrash)
@interface NSMutableArray (MOCrash)

@end

@implementation NSMutableArray (MOCrash)
//objectAtIndex:
- (id)MOCrash_MArrayObjectAtIndex:(NSUInteger)index{
    if (index >= self.count) {
        MOCrash_Array_BeyondBounds_ErrorHandler(@"__NSArrayM",NSStringFromSelector(_cmd),(unsigned long)index);
        return nil;
    }
    return [self MOCrash_MArrayObjectAtIndex:index];
}

//objectAtIndexedSubscript
- (id)MOCrash_MArrayobjectAtIndexedSubscript:(NSUInteger)idx{
    if (idx >= self.count) {
        //记录错误
        NSString *errorInfo = [NSString stringWithFormat:@"*** -[__NSArrayM objectAtIndexedSubscript:]: index %ld beyond bounds [0 .. %ld]'",(unsigned long)idx,(unsigned long)self.count];
        MOCrash_Container_ErrorHandler(MOCrashErrorArray_Beyond, errorInfo);
        return nil;
    }
    return [self MOCrash_MArrayobjectAtIndexedSubscript:idx];
}

//removeObjectAtIndex:
- (void)MOCrash_MArrayRemoveObjectAtIndex:(NSUInteger)index{
    if (index >= self.count) {
        NSString *errorInfo = [NSString stringWithFormat:@"*** -[__NSArrayM removeObjectsInRange:]: range {%ld, 1} extends beyond bounds [0 .. %ld]",(unsigned long)index,(unsigned long)self.count];
        MOCrash_ArrayM_BeyondBounds_ErrorHandler(errorInfo);
        return;
    }
    [self MOCrash_MArrayRemoveObjectAtIndex:index];
}


- (void)MOCrash_MArrayRemoveObjectsInRange:(NSRange)range{
    if (range.location+range.length>self.count) {
        NSString *errorInfo = [NSString stringWithFormat:@"*** -[__NSArrayM removeObjectsInRange:]: range {%ld, %ld} extends beyond bounds [0 .. %ld]",(unsigned long)range.location,(unsigned long)range.length,(unsigned long)self.count];
        MOCrash_ArrayM_BeyondBounds_ErrorHandler(errorInfo);
        return;
    }
    [self MOCrash_MArrayRemoveObjectsInRange:range];
}

//添加数组元素
- (void)MOCrash_addObject:(id)anObject {
    if (anObject) {
        [self MOCrash_addObject:anObject];
    } else {
        @try {
            [self MOCrash_addObject:anObject];
        } @catch (NSException *exception) {
            MOCrash_ArrayM_NilObject_ErrorHandler(@"***  -[__NSArrayM insertObject:atIndex:]: object cannot be nil");
        }
    }
}


//insertObject:atIndex:
- (void)MOCrash_MArrayinsertObject:(id)anObject atIndex:(NSUInteger)index{
    if (anObject == nil) {
        MOCrash_ArrayM_NilObject_ErrorHandler(@"***  -[__NSArrayM insertObject:atIndex:]: object cannot be nil");
        return;
    }
    if (index > self.count) {
        NSString *errorInfo = [NSString stringWithFormat:@"*** -[__NSArrayM insertObject:atIndex:]: index %ld beyond bounds [0 .. %ld]",(unsigned long)index,(unsigned long)self.count];
        MOCrash_ArrayM_BeyondBounds_ErrorHandler(errorInfo);
        return;
    }
    [self MOCrash_MArrayinsertObject:anObject atIndex:index];
}

- (void)MOCrash_MArrayInsertObjects:(NSArray *)objects atIndexes:(NSIndexSet *)indexes{
    if (indexes.firstIndex > self.count) {
        NSString *errorInfo = [NSString stringWithFormat:@"*** -[NSMutableArray insertObjects:atIndexes:]: index %ld in index set beyond bounds [0 .. %ld]",(unsigned long)indexes.firstIndex,(unsigned long)self.count];
        MOCrash_ArrayM_BeyondBounds_ErrorHandler(errorInfo);
        return;
    }else if (objects.count != (indexes.count)){
        NSString *errorInfo = [NSString stringWithFormat:@"*** -[NSMutableArray insertObjects:atIndexes:]: count of array (%ld) differs from count of index set (%ld)",(unsigned long)objects.count,(unsigned long)indexes.count];
        MOCrash_ArrayM_BeyondBounds_ErrorHandler(errorInfo);
        return;
    }
    [self MOCrash_MArrayInsertObjects:objects atIndexes:indexes];
}

//replaceObjectAtIndex
- (void)MOCrash_replaceObjectAtIndex:(NSUInteger)index withObject:(id)anObject{
    if (anObject == nil) {
        MOCrash_ArrayM_NilObject_ErrorHandler(@"***  -[__NSArrayM replaceObjectAtIndex:withObject:]: object cannot be nil");
        return;
    }
    if (index >= self.count) {
        NSString *errorInfo = [NSString stringWithFormat:@"*** -[__NSArrayM replaceObjectAtIndex:withObject:]: index %ld beyond bounds [0 .. %ld]",(unsigned long)index,(unsigned long)self.count];
        MOCrash_ArrayM_BeyondBounds_ErrorHandler(errorInfo);
        return;
    }
    [self MOCrash_replaceObjectAtIndex:index withObject:anObject];
}

- (void)MOCrash_replaceObjectsAtIndexes:(NSIndexSet *)indexes withObjects:(NSArray *)objects{
    if (indexes.lastIndex >= self.count||indexes.firstIndex >= self.count) {
        NSString *errorInfo = [NSString stringWithFormat:@"*** -[__NSArrayM replaceObjectsInRange:withObjects:count:]: range {%ld, %ld} extends beyond bounds [0 .. %ld]",(unsigned long)indexes.firstIndex,(unsigned long)indexes.count,(unsigned long)self.count];
        MOCrash_ArrayM_BeyondBounds_ErrorHandler(errorInfo);
    }else{
        [self MOCrash_replaceObjectsAtIndexes:indexes withObjects:objects];
    }
}

-(void)MOCrash_replaceObjectsInRange:(NSRange)range withObjectsFromArray:(NSArray *)otherArray{
    if (range.location+range.length > self.count) {
        NSString *errorInfo = [NSString stringWithFormat:@"*** -[NSMutableArray replaceObjectsInRange:withObjectsFromArray:]: range {%ld, %ld} extends beyond bounds [0 .. %ld]",(unsigned long)range.location,(unsigned long)range.length,(unsigned long)self.count];
        MOCrash_ArrayM_BeyondBounds_ErrorHandler(errorInfo);
    }else{
        [self MOCrash_replaceObjectsInRange:range withObjectsFromArray:otherArray];
    }
}

- (void)MOCrash_setObject:(id)obj atIndexedSubscript:(NSUInteger)idx {
    if (obj && idx <= self.count) {
        [self MOCrash_setObject:obj atIndexedSubscript:idx];
    } else {
        @try {
            [self MOCrash_setObject:obj atIndexedSubscript:idx];
        } @catch (NSException *exception) {
            NSString *errorInfo = [NSString stringWithFormat:@"*** -[__NSArrayM setObject:atIndexedSubscript:]: "];
            MOCrash_ArrayM_BeyondBounds_ErrorHandler(errorInfo);
        }
    }
}

@end


#pragma mark - NSDictionary (MOCrash)
@interface NSDictionary (MOCrash)

@end

@implementation NSDictionary  (MOCrash)

+ (instancetype)MOCrash_dictionaryWithObjects:(id  _Nonnull const [])objects forKeys:(id<NSCopying>  _Nonnull const [])keys count:(NSUInteger)cnt{
    return [self MOCrash_dictionaryWithObjects:objects forKeys:keys count:cnt];
}

+ (instancetype)MOCrash_dictionaryWithObjects:(NSArray *)objects forKeys:(NSArray<id<NSCopying>> *)keys{
    if (objects.count != keys.count) {
        NSString *errorInfo = [NSString stringWithFormat:@"*** -[NSDictionary initWithObjects:forKeys:]: count of objects (%ld) differs from count of keys (%ld)",(unsigned long)objects.count,(unsigned long)keys.count];
        MOCrash_Dictionary_ErrorHandler(errorInfo);
        return nil;
    }
    NSUInteger index = 0;
    id _Nonnull objectsNew[objects.count];
    id <NSCopying> _Nonnull keysNew[keys.count];
    for (int i = 0; i<keys.count; i++) {
        if (objects[i] && keys[i]) {
            objectsNew[index] = objects[i];
            keysNew[index] = keys[i];
            index ++;
        }else{
            NSString *errorInfo = [NSString stringWithFormat:@"*** -[__NSPlaceholderDictionary initWithObjects:forKeys:count:]: attempt to insert nil object from objects[%d]",i];
            MOCrash_Dictionary_ErrorHandler(errorInfo);
        }
    }
    return [self MOCrash_dictionaryWithObjects:[NSArray arrayWithObjects:objectsNew count:index] forKeys: [NSArray arrayWithObjects:keysNew count:index]];
}

- (instancetype)MOCrash_initWithObjects:(id  _Nonnull const [])objects forKeys:(id<NSCopying>  _Nonnull const [])keys count:(NSUInteger)cnt{
    NSUInteger index = 0;
    id _Nonnull objectsNew[cnt];
    id <NSCopying> _Nonnull keysNew[cnt];
    //'*** -[NSDictionary initWithObjects:forKeys:]: count of objects (1) differs from count of keys (0)'
    for (int i = 0; i<cnt; i++) {
        if (objects[i] && keys[i]) {//可能存在nil的情况
            objectsNew[index] = objects[i];
            keysNew[index] = keys[i];
            index ++;
        }else{
            NSString *errorInfo = [NSString stringWithFormat:@"*** -[__NSPlaceholderDictionary initWithObjects:forKeys:count:]: attempt to insert nil object from objects[%d]",i];
            MOCrash_Dictionary_ErrorHandler(errorInfo);
        }
    }
    return [self MOCrash_initWithObjects:objectsNew forKeys:keysNew count:index];
}

@end


#pragma mark - NSMutableDictionary (MOCrash)
@interface NSMutableDictionary (MOCrash)

@end

@implementation NSMutableDictionary  (MOCrash)

//setObject:forKey:
- (void)MOCrash_dictionaryMSetObject:(id)anObject forKey:(id<NSCopying>)aKey{
    if (anObject == nil || aKey == nil) {
        NSString * errorInfo = @"*** setObjectForKey: object or key cannot be nil";
        MOCrash_DictionaryM_ErrorHandler(errorInfo);
    }else{
        [self MOCrash_dictionaryMSetObject:anObject forKey:aKey];
    }
}

//removeObjectForKey:
- (void)MOCrash_dictionaryMRemoveObjectForKey:(id)aKey{
    if (aKey == nil) {
        NSString *errorInfo = @"*** -[__NSDictionaryM removeObjectForKey:]: key cannot be nil";
        MOCrash_DictionaryM_ErrorHandler(errorInfo);

    }else{
        [self MOCrash_dictionaryMRemoveObjectForKey:aKey];
    }
}

@end


#pragma mark - NSString (MOCrash)
@interface NSString (MOCrash)

@end

@implementation NSString  (MOCrash)
- (unichar)MOCrash_characterAtIndex:(NSUInteger)index{
    if (index>=self.length) {
        unichar characteristic = 0;
        NSString *errorInfo = @"*** -[__NSCFConstantString characterAtIndex:]: Range or index out of bounds";
        MOCrash_Container_ErrorHandler(MOCrashErrorString_Beyond, errorInfo);
        return characteristic;
    }
    return [self MOCrash_characterAtIndex:index];
}

- (NSString *)MOCrash_substringFromIndex:(NSUInteger)from{
    id instance = nil;
    @try {
        instance = [self MOCrash_substringFromIndex:from];
    }
    @catch (NSException *exception) {
        NSString *errorInfo = [NSString stringWithFormat:@"*** -[__NSCFConstantString substringFromIndex:]: Index %ld out of bounds; string length %ld",(unsigned long)from,(unsigned long)self.length];
        MOCrash_Container_ErrorHandler(MOCrashErrorString_Beyond, errorInfo);
    }
    @finally {
        return instance;
    }
}

- (NSString *)MOCrash_substringToIndex:(NSUInteger)to{
    id instance = nil;
    @try {
        instance = [self MOCrash_substringToIndex:to];
    }
    @catch (NSException *exception) {
        NSString *errorInfo = [NSString stringWithFormat:@"*** -[__NSCFConstantString substringToIndex:]: Index %ld out of bounds; string length %ld",(unsigned long)to,(unsigned long)self.length];
        MOCrash_Container_ErrorHandler(MOCrashErrorString_Beyond, errorInfo);
    }
    @finally {
        return instance;
    }
}

- (NSString *)MOCrash_substringWithRange:(NSRange)range{
    id instance = nil;
    @try {
        instance = [self MOCrash_substringWithRange:range];
    }
    @catch (NSException *exception) {
        NSString *errorInfo = [NSString stringWithFormat:@"*** -[__NSCFConstantString MOCrash_substringWithRange:]: Range {%ld, %ld} out of bounds; string length %ld",(unsigned long)range.location,(unsigned long)range.length,(unsigned long)self.length];
        MOCrash_Container_ErrorHandler(MOCrashErrorString_Beyond, errorInfo);
    }
    @finally {
        return instance;
    }
}
@end


#pragma mark - NSMutableString (MOCrash)
@interface NSMutableString (MOCrash)

@end

@implementation NSMutableString  (MOCrash)
- (void)MOCrash_insertString:(NSString *)aString atIndex:(NSUInteger)loc{
    if (loc > self.length) {
        NSString *errorInfo = [NSString stringWithFormat:@"*** -[__NSCFString insertString:atIndex:]: Range or index out of bounds"];
        MOCrash_Container_ErrorHandler(MOCrashErrorString_Beyond, errorInfo);
    }else{
        [self MOCrash_insertString:aString atIndex:loc];
    }
}

- (void)MOCrash_deleteCharactersInRange:(NSRange)range{
    if (range.location+range.length > self.length) {
        NSString *errorInfo = [NSString stringWithFormat:@"*** -[__NSCFString deleteCharactersInRange:]: Range or index out of bounds"];
        MOCrash_Container_ErrorHandler(MOCrashErrorString_Beyond, errorInfo);
        if (range.location < self.length) {
            [self MOCrash_deleteCharactersInRange:NSMakeRange(range.location, self.length-range.location)];
        }
    }else{
        [self MOCrash_deleteCharactersInRange:range];
    }
}

@end


#pragma mark -
#pragma mark - MOCrashContainers

@implementation MOCrashContainers

+ (void)MOCrashExchangeContainersMethodsWithCatchErrorHandler:(void(^)(MOCrashError * error))errorHandler{
    _containerErrorHandler = errorHandler;
    //NSArray
    [self exchangeMethodsInNSArray];
    //NSMutableArray
    [self exchangeMethodsInNSMutableArray];
    //NSDictionary
    [self exchangeMethodsInNSDictionary];
    //NSMutableDictionary
    [self exchangeMethodsInNSMutableDictionary];
    //NSString
    [self exchangeMethodsInNSString];
    //NSMutableString
    [self exchangeMethodsInNSMutableString];
}

+ (void)exchangeMethodsInNSArray{
    Class __NSArray = NSClassFromString(@"NSArray");
    Class __NSArrayI = NSClassFromString(@"__NSArrayI");
    Class __NSSingleObjectArrayI = NSClassFromString(@"__NSSingleObjectArrayI");
    Class __NSArray0 = NSClassFromString(@"__NSArray0");
    Class __NSPlaceholderArray = NSClassFromString(@"__NSPlaceholderArray");
    
    
    //insertNil
    MOCrash_EXChangeClassMethod(__NSArray, @selector(arrayWithObjects:count:), @selector(MOCrash_ArrayWithObjects:count:));
    
    MOCrash_EXChangeInstanceMethod(__NSPlaceholderArray, @selector(initWithObjects:count:), __NSPlaceholderArray, @selector(MOCrash_initWithObjects:count:));
    
    //objectAtIndex:
    MOCrash_EXChangeInstanceMethod(__NSArrayI, @selector(objectAtIndex:), __NSArrayI, @selector(MOCrash__NSArrayIObjectAtIndex:));
    MOCrash_EXChangeInstanceMethod(__NSArrayI, @selector(objectAtIndexedSubscript:), __NSArrayI, @selector(MOCrash_objectAtIndexedSubscript:));
//#endif
    MOCrash_EXChangeInstanceMethod(__NSSingleObjectArrayI, @selector(objectAtIndex:), __NSSingleObjectArrayI, @selector(MOCrash__NSSingleObjectArrayIObjectAtIndex:));
    MOCrash_EXChangeInstanceMethod(__NSArray0, @selector(objectAtIndex:), __NSArray0, @selector(MOCrash__NSArray0ObjectAtIndex:));
}

+ (void)exchangeMethodsInNSMutableArray{
    Class arrayMClass = NSClassFromString(@"__NSArrayM");
    MOCrash_EXChangeInstanceMethod(arrayMClass, @selector(objectAtIndex:), arrayMClass, @selector(MOCrash_MArrayObjectAtIndex:));
    MOCrash_EXChangeInstanceMethod(arrayMClass, @selector(objectAtIndexedSubscript:), arrayMClass, @selector(MOCrash_MArrayobjectAtIndexedSubscript:));
//#endif
    //remove
    MOCrash_EXChangeInstanceMethod(arrayMClass, @selector(removeObjectAtIndex:), arrayMClass, @selector(MOCrash_MArrayRemoveObjectAtIndex:));
    MOCrash_EXChangeInstanceMethod(arrayMClass, @selector(removeObjectsInRange:), arrayMClass, @selector(MOCrash_MArrayRemoveObjectsInRange:));
    //add
    MOCrash_EXChangeInstanceMethod(arrayMClass, @selector(addObject:), arrayMClass, @selector(MOCrash_addObject:));
    //insert
    MOCrash_EXChangeInstanceMethod(arrayMClass, @selector(insertObject:atIndex:), arrayMClass, @selector(MOCrash_MArrayinsertObject:atIndex:));
    MOCrash_EXChangeInstanceMethod(arrayMClass, @selector(insertObjects:atIndexes:), arrayMClass, @selector(MOCrash_MArrayInsertObjects:atIndexes:));
    //replace
    MOCrash_EXChangeInstanceMethod(arrayMClass, @selector(replaceObjectAtIndex:withObject:), arrayMClass, @selector(MOCrash_replaceObjectAtIndex:withObject:));
    MOCrash_EXChangeInstanceMethod(arrayMClass, @selector(replaceObjectsAtIndexes:withObjects:), arrayMClass, @selector(MOCrash_replaceObjectsAtIndexes:withObjects:));
    MOCrash_EXChangeInstanceMethod(arrayMClass, @selector(replaceObjectsInRange:withObjectsFromArray:), arrayMClass, @selector(MOCrash_replaceObjectsInRange:withObjectsFromArray:));
    // setobjec
    MOCrash_EXChangeInstanceMethod(arrayMClass, @selector(setObject:atIndexedSubscript:), arrayMClass, @selector(MOCrash_setObject:atIndexedSubscript:));
}

+ (void)exchangeMethodsInNSDictionary{
    Class dictionaryClass = NSClassFromString(@"NSDictionary");
    Class __NSPlaceholderDictionaryClass = NSClassFromString(@"__NSPlaceholderDictionary");
    MOCrash_EXChangeClassMethod(dictionaryClass, @selector(dictionaryWithObjects:forKeys:count:), @selector(MOCrash_dictionaryWithObjects:forKeys:count:));
    MOCrash_EXChangeInstanceMethod(__NSPlaceholderDictionaryClass, @selector(initWithObjects:forKeys:count:), __NSPlaceholderDictionaryClass, @selector(MOCrash_initWithObjects:forKeys:count:));
}

+ (void)exchangeMethodsInNSMutableDictionary{
    Class dictionaryM = NSClassFromString(@"__NSDictionaryM");
    MOCrash_EXChangeInstanceMethod(dictionaryM, @selector(setObject:forKey:), dictionaryM, @selector(MOCrash_dictionaryMSetObject:forKey:));
    MOCrash_EXChangeInstanceMethod(dictionaryM, @selector(removeObjectForKey:), dictionaryM, @selector(MOCrash_dictionaryMRemoveObjectForKey:));
}

+ (void)exchangeMethodsInNSString{
    Class stringClass = NSClassFromString(@"__NSCFConstantString");
    MOCrash_EXChangeInstanceMethod(stringClass, @selector(characterAtIndex:), stringClass, @selector(MOCrash_characterAtIndex:));
    MOCrash_EXChangeInstanceMethod(stringClass, @selector(substringFromIndex:), stringClass, @selector(MOCrash_substringFromIndex:));
    MOCrash_EXChangeInstanceMethod(stringClass, @selector(substringToIndex:), stringClass, @selector(MOCrash_substringToIndex:));
    MOCrash_EXChangeInstanceMethod(stringClass, @selector(substringWithRange:), stringClass, @selector(MOCrash_substringWithRange:));
}

+ (void)exchangeMethodsInNSMutableString{
    Class stringClass = NSClassFromString(@"__NSCFString");
    MOCrash_EXChangeInstanceMethod(stringClass, @selector(insertString:atIndex:), stringClass, @selector(MOCrash_insertString:atIndex:));
    MOCrash_EXChangeInstanceMethod(stringClass, @selector(deleteCharactersInRange:), stringClass, @selector(MOCrash_deleteCharactersInRange:));
}

@end

