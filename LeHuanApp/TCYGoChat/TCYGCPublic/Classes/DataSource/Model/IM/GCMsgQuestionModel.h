//
//  GCMsgQuestionModel.h
//  GCIM
//
//  Created by xqh on 2022/3/2.
//
// 问答模型
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class GCMsgQuestionAnswerModel;

@interface GCMsgQuestionModel : NSObject

///问题id
@property (nonatomic, assign) int64_t questId;
///问题描述
@property (nonatomic, copy) NSString *desc;

@property (nonatomic, strong) NSArray <GCMsgQuestionAnswerModel *>*answers;

@end



@interface GCMsgQuestionAnswerModel : NSObject

///问题描述
@property (nonatomic, copy) NSString *answer;


@end

@interface GCMsgQuestionModelList : NSObject

///问题描述
@property (nonatomic, copy) NSArray <GCMsgQuestionModel *> *questions;

///获取的时间，本地用
@property (nonatomic, assign) int64_t timestamp;


@end


NS_ASSUME_NONNULL_END
