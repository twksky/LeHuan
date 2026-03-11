//
//  NSObject+GCSwizzle.h
//  LeHuanApp
//
//  Created by twksky on 2025/2/20.
//

#import <Foundation/Foundation.h>


@interface NSObject (GCSwizzle)


/**
 swizzle 类方法
 
 @param oriSel 原有的方法
 @param swiSel swizzle的方法
 */
+ (void)gc_swizzleClassMethodWithOriginSel:(SEL)oriSel swizzledSel:(SEL)swiSel;

/**
 swizzle 实例方法
 
 @param oriSel 原有的方法
 @param swiSel swizzle的方法
 */
+ (void)gc_swizzleInstanceMethodWithOriginSel:(SEL)oriSel swizzledSel:(SEL)swiSel;

@end

@interface UIView (LHExt)

@end

@interface UIImageView (LHExt)

@end

