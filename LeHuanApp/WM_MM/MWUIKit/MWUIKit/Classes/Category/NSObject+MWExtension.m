//
//  NSObject+Extension.m
//  GCPublic
//
//  Created by xqh on 2022/1/18.
//

#import "NSObject+MWExtension.h"
#import <objc/message.h>
#import <objc/runtime.h>


#define _MWUITypeEncodingDetectorGenerator(_TypeInFunctionName, _typeForEncode) \
    CG_INLINE BOOL is##_TypeInFunctionName##TypeEncoding(const char *typeEncoding) {\
        return strncmp(@encode(_typeForEncode), typeEncoding, strlen(@encode(_typeForEncode))) == 0;\
    }\
    CG_INLINE BOOL is##_TypeInFunctionName##Ivar(Ivar ivar) {\
        return is##_TypeInFunctionName##TypeEncoding(ivar_getTypeEncoding(ivar));\
    }

_MWUITypeEncodingDetectorGenerator(Char, char)
_MWUITypeEncodingDetectorGenerator(Int, int)
_MWUITypeEncodingDetectorGenerator(Short, short)
_MWUITypeEncodingDetectorGenerator(Long, long)
_MWUITypeEncodingDetectorGenerator(LongLong, long long)
_MWUITypeEncodingDetectorGenerator(NSInteger, NSInteger)
_MWUITypeEncodingDetectorGenerator(UnsignedChar, unsigned char)
_MWUITypeEncodingDetectorGenerator(UnsignedInt, unsigned int)
_MWUITypeEncodingDetectorGenerator(UnsignedShort, unsigned short)
_MWUITypeEncodingDetectorGenerator(UnsignedLong, unsigned long)
_MWUITypeEncodingDetectorGenerator(UnsignedLongLong, unsigned long long)
_MWUITypeEncodingDetectorGenerator(NSUInteger, NSUInteger)
_MWUITypeEncodingDetectorGenerator(Float, float)
_MWUITypeEncodingDetectorGenerator(Double, double)
_MWUITypeEncodingDetectorGenerator(CGFloat, CGFloat)
_MWUITypeEncodingDetectorGenerator(BOOL, BOOL)
_MWUITypeEncodingDetectorGenerator(Void, void)
_MWUITypeEncodingDetectorGenerator(Character, char *)
_MWUITypeEncodingDetectorGenerator(Object, id)
_MWUITypeEncodingDetectorGenerator(Class, Class)
_MWUITypeEncodingDetectorGenerator(Selector, SEL)

@implementation NSObject (MWExtension)


- (id)mwui_performSelector:(SEL)selector withArguments:(void *)firstArgument, ... {
    NSInvocation *invocation = [NSInvocation invocationWithMethodSignature:[self methodSignatureForSelector:selector]];
    [invocation setTarget:self];
    [invocation setSelector:selector];
    
    if (firstArgument) {
        va_list valist;
        va_start(valist, firstArgument);
        [invocation setArgument:firstArgument atIndex:2];// 0->self, 1->_cmd
        
        void *currentArgument;
        NSInteger index = 3;
        while ((currentArgument = va_arg(valist, void *))) {
            [invocation setArgument:currentArgument atIndex:index];
            index++;
        }
        va_end(valist);
    }
    
    [invocation invoke];

//    [self printMethodNamesOfClass:self.class];
    const char *typeEncoding = method_getTypeEncoding(class_getInstanceMethod(object_getClass(self), selector));
    if (isObjectTypeEncoding(typeEncoding)) {
        __unsafe_unretained id returnValue;
        [invocation getReturnValue:&returnValue];
        return returnValue;
    }
    return nil;
}


- (void)mwui_performSelector:(SEL)selector withPrimitiveReturnValue:(void *)returnValue {
    [self mwui_performSelector:selector withPrimitiveReturnValue:returnValue arguments:nil];
}

- (void)mwui_performSelector:(SEL)selector withPrimitiveReturnValue:(void *)returnValue arguments:(void *)firstArgument, ... {
    NSMethodSignature *methodSignature = [self methodSignatureForSelector:selector];
    NSAssert(methodSignature, @"NSObject (Extension)", @"- [%@ mwui_performSelector:@selector(%@)] 失败，方法不存在。", NSStringFromClass(self.class), NSStringFromSelector(selector));
    NSInvocation *invocation = [NSInvocation invocationWithMethodSignature:methodSignature];
    [invocation setTarget:self];
    [invocation setSelector:selector];
    
    if (firstArgument) {
        va_list valist;
        va_start(valist, firstArgument);
        [invocation setArgument:firstArgument atIndex:2];// 0->self, 1->_cmd
        
        void *currentArgument;
        NSInteger index = 3;
        while ((currentArgument = va_arg(valist, void *))) {
            [invocation setArgument:currentArgument atIndex:index];
            index++;
        }
        va_end(valist);
    }
    
    [invocation invoke];
    
    if (returnValue) {
        [invocation getReturnValue:returnValue];
    }
}

@end
