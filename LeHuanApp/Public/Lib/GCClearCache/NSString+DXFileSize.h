//
//  NSString+DXFileSize.h
//  
//
//  Created by 李东喜 on 14/11/17.
//  Copyright © 2014年 .
//

#import <Foundation/Foundation.h>

@interface NSString (DXFileSize)
/**
 *  根据路径 返回文件大小 ///<计算文件大小 G M KB B
 *
 *  @return str
 */
- (NSString *)fileSizeStr;
/**
 *  通过路径 返回 文件大小 longlong
 *
 *  @return long long byte字节
 */
- (unsigned long long)fileSizelonglong;
@end
