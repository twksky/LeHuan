//
//  GCCacheManager.h
//  TestProject
//
//  Created by Guohx on 16/5/17.
//
//

#import <Foundation/Foundation.h>
#import "NSString+DXFileSize.h" ///<计算文件大小 G M KB B

typedef void(^cleanCacheBlock)(void);


@interface QX9_GCCacheManager_MY7 : NSObject


/**
 过滤掉不清除的文件内容， 计算不计算，删除不删除
 */
@property (nonatomic, strong) NSMutableArray <NSString *> * exceptFileNameArr;

- (instancetype)new __attribute__((unavailable("new not available, call shareInstance instead")));
- (instancetype)init __attribute__((unavailable("new not available, call shareInstance instead")));

+ (instancetype)shareInstance;




/**
 *  清理缓存 Cache文件
 */
-(void)cleanCache:(cleanCacheBlock)block;

/**
 *  整个缓存目录的大小 Cache 
 */
- (float)fileCacheSize;

/**
 *  计算单个文件大小
 */
- (float)fileSizeAtPath:(NSString *)filePath;

@end
