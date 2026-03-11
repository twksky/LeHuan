//
//  MWAmrFileTool.h
//  Masonry
//
//  Created by MOiMac on 2020/5/14.
//

#import <Foundation/Foundation.h>

 
NS_ASSUME_NONNULL_BEGIN

@interface MWAmrFileTool : NSObject

+ (NSString *)cacheDirectory;

// 根据子路径创建路径
+ (NSString *)createPathWithChildPath:(NSString *)childPath;

// 是否存在该路径
+ (BOOL)fileExistsAtPath:(NSString *)path;

// 删除路径下的文件
+ (BOOL)removeFileAtPath:(NSString *)path;

// 文件路径
+ (NSString *)filePathWithName:(NSString *)fileKey
                       orgName:(NSString *)name
                          type:(NSString *)type;

// 文件主目录
+ (NSString *)fileMainPath;

// 文件大小
+ (CGFloat)fileSizeWithPath:(NSString *)path;

// 小于1024显示KB，否则显示MB
+ (NSString *)filesize:(NSString *)path;
+ (NSString *)fileSizeWithInteger:(NSUInteger)integer;

// 清除NSUserDefaults
+ (void)clearUserDefaults;

// copy file
+ (BOOL)copyFileAtPath:(NSString *)path
                toPath:(NSString *)toPath;

//+ (NSString *)filePathWithFileName:(NSString *)fileName;
//
//+ (NSString *)getFilePathWithFileName:(NSString *)fileName;

@end

NS_ASSUME_NONNULL_END
