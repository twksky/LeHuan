//
//  GCVersionCheckModel.h
//  GCPublic
//
//  Created by pst on 2022/3/3.
//
//  版本更新检查model
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN


@interface GCVersionModel : NSObject

/* 操作系统：安卓：1；iOS：2 */
@property(nonatomic,assign)NSInteger clientType;
/** 内部版本  app本身的版本*/
@property (nonatomic, assign) int32_t       innerVersion;
/** 外部版本 iOS 暂时没用*/
@property(nonatomic, copy) NSString         *outerVersion;
/** 更新详情 */
@property(nonatomic, copy) NSString         *versionDetailInfo;
/** 下载地址 */
@property(nonatomic, copy) NSString         *url;
/** 版本时间 */
@property (nonatomic, assign) int64_t       releaseTime;
/** 是否强更 1: 强更 2:不强更 */
@property (nonatomic, assign) int32_t       forceUpdate;
/** 弹窗提示频率 0无提示 1仅一次 */
@property (nonatomic, assign) int32_t       popupTime;
/** 审核状态 1:审核通过 2:审核中 */
@property (nonatomic, assign) int32_t       auditStatus;
@end

@interface GCVersionCheckModel : NSObject

/** 版本信息 */
@property (nonatomic, strong) GCVersionModel *version;
/** 是否有更新 */
@property (nonatomic, assign) BOOL       upgrade;
/** 是否是强制更新 */
@property (nonatomic, assign) BOOL       forceUpdate;
/**当前 版本信息 */
@property (nonatomic, strong) GCVersionModel *curVersion;

@end

NS_ASSUME_NONNULL_END
