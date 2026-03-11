//
//  HorseRaceLampModel.h
//  AFBrowser
//
//  Created by Apple on 2023/3/18.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface HorseRaceLampModel : NSObject


@property (nonatomic, copy) NSString *title;  //文字内容

@property (nonatomic, assign) CGFloat width;  //视图总宽度

- (CGFloat)widthForTitle;


@end

NS_ASSUME_NONNULL_END
