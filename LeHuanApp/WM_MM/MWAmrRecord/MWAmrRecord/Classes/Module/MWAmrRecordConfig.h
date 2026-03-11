//
//  MWAmrRecordConfig.h
//  MWAmrRecord
//
//  Created by MOiMac on 2021/4/30.
//

#import <Foundation/Foundation.h>

 
@interface MWAmrRecordConfig : NSObject

/// 录制.wav文件路径(有值时不使用recordFileName和recordChildPath)
@property (nonatomic, copy) NSString *recordFilePath;
/// 录制文件名 (不传的话由内部根据时间戳生成)，startRecording前不改变的话会覆盖上次该文件名的文件
@property (nonatomic, copy) NSString *recordFileName;
/// 录制文件存储主路径 (不传为默认)
@property (nonatomic, copy) NSString *recordChildPath;

/// 最小时间
@property (nonatomic, assign) float recordMinDura;
/// 最大时间
@property (nonatomic, assign) float recordMaxDura;
/// 录制时progress代理间隔时长 default :1.0
@property (nonatomic, assign) float progressDuration;
/// 播放时progress代理间隔时长 default :0.1
@property (nonatomic, assign) float playProgressDuration;


@end

 
