//
//  GCRoomMessageContent.m
//  GCPublic
//
//  Created by alfie on 2022/4/26.
//

#import "GCRoomMessageContent.h"
#import <YYModel/YYModel.h>


@implementation GCRoomMessageContent

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"offlineTimestamp" : @"countdownEndTime",
        @"infoType" : @"field",
        @"infoValue" : @"value",
        @"onMicRequestsNum" : @"applyNum",
    };
}
- (GCMessageType)msgType {
    return GCMessageType_AudioRoom;
}

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        @"topThree": GCAudioRoomRankItem.class
    };
}

- (NSString *)modelToDto {
    NSDictionary *dic = self.yy_modelToJSONObject;
    return @{@"payload":dic ? dic.yy_modelToJSONString :@{},@"type":@(self.type)}.yy_modelToJSONString;
}

@end

@implementation GCAudioRoomRankItem

@end
