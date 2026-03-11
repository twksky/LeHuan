//
//  GCMineVoiceSignStatusModel.h
//  AFBrowser
//
//  Created by pst on 2022/2/14.
//

#import <Foundation/Foundation.h>
#import <GCPublic/GCApi+Mine.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMineVoiceSignStatusModel_MY7 : NSObject
/** 语音签名状态 */
@property (nonatomic, assign) GCVoiceSignRecordStatusType status;
/** 提示信息 */
@property (nonatomic, strong) NSString *msg;
@end

NS_ASSUME_NONNULL_END
