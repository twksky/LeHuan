//
//  GCCacheManager.m
//  TestProject
//
//  Created by Guohx on 16/5/17.
//
//

#import "QX9_GCCacheManager_MY7.h"


#import <SDWebImage/SDImageCache.h>

@implementation QX9_GCCacheManager_MY7


+ (instancetype)shareInstance {
    static QX9_GCCacheManager_MY7 * instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[QX9_GCCacheManager_MY7 alloc] initUniqueInstance];
        instance.exceptFileNameArr = [NSMutableArray array];
    });
    return instance;
}

-(instancetype)initUniqueInstance {
    return [super init];
}
/**
 *  清理缓存
 */
- (void)cleanCache:(cleanCacheBlock)block
{
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        //文件路径
        NSString *directoryPath=[NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES) firstObject];

        NSArray *subpaths = [[NSFileManager defaultManager] contentsOfDirectoryAtPath:directoryPath error:nil];

        for (NSString *subPath in subpaths) {

            if ([self.exceptFileNameArr containsObject:subPath]) {
                continue;
            }
            NSString *filePath = [directoryPath stringByAppendingPathComponent:subPath];
            [[NSFileManager defaultManager] removeItemAtPath:filePath error:nil];
        }
        //返回主线程
        dispatch_async(dispatch_get_main_queue(), ^{
            block();
        });
    });

}
/**
 *  计算整个目录大小 M
 */
- (float)fileCacheSize
{
    NSString *folderPath=[NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES) firstObject];

    return [self fileSizeAtPath:folderPath];
}
/**
 *  计算单个文件大小
 */
- (float)fileSizeAtPath:(NSString *)filePath {

    NSString *folderPath= filePath;

    NSFileManager * manager=[NSFileManager defaultManager ];
    if (![manager fileExistsAtPath :folderPath]) {
        return 0 ;
    }
    NSEnumerator *childFilesEnumerator = [[manager subpathsAtPath :folderPath] objectEnumerator ];
    NSString * fileName;
    float folderSize = 0;
    while ((fileName = [childFilesEnumerator nextObject ]) != nil ){

        if ([self.exceptFileNameArr containsObject:fileName]) {
            continue;
        }
        NSString * fileAbsolutePath = [folderPath stringByAppendingPathComponent :fileName];
        folderSize += [manager attributesOfItemAtPath:fileAbsolutePath error:nil].fileSize;//[manager fileSizeAtPath:fileAbsolutePath];
    }
    return folderSize/( 1024.0 * 1024.0 );

}


@end
