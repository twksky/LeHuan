//
//  GCMsgQuestionModel.m
//  GCIM
//
//  Created by xqh on 2022/3/2.
//

#import "GCMsgQuestionModel.h"

@implementation GCMsgQuestionModel

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{@"questId" : @"id",};
}

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"answer" : [GCMsgQuestionAnswerModel class]};
}


@end




@implementation GCMsgQuestionAnswerModel

@end



@implementation GCMsgQuestionModelList

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"questions" : [GCMsgQuestionModel class]};
}

@end

