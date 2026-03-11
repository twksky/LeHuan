//
//  NSArray+MWExtension.h
//  MWUIKit
//
//  Created by xqh on 2022/1/18.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSArray<ObjectType> (MWExtension)

/**
*  转换数组元素，将每个 item 都经过 block 转换成一遍 返回转换后的新数组
*/
- (NSArray *)mwui_mapWithBlock:(id (NS_NOESCAPE^)(ObjectType item))block;

@end

NS_ASSUME_NONNULL_END
