//
//  QX9_GCMatchItems_MY7.h
//  GCPublic
//
//  Created by Apple on 2024/5/9.
//

#import <Foundation/Foundation.h>


NS_ASSUME_NONNULL_BEGIN


@class QX9_GCRtcCallTimeItem_MY7;


@interface QX9_GCRtcCallTimeInfo_MY7 : NSObject




@property (nonatomic, strong) NSArray<QX9_GCRtcCallTimeItem_MY7 *> *record;
@end




@interface QX9_GCRtcCallTimeItem_MY7 : NSObject


@property (nonatomic, assign)int32_t duration;
@property (nonatomic, copy)NSString *room;


@end


NS_ASSUME_NONNULL_END
