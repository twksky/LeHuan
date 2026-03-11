//
//  QX9_GCDataUtils_MY7.m
//  GCPublic
//
//  Created by Apple on 2023/6/3.
//

#import "QX9_GCDataUtils_MY7.h"
#import "HttpUtil.h"
#import "NSDate+Extension.h"
#import "MWCache+MemoryAndDisk.h"
#import "GCDefines_Macro.h"
#import "MWCache+Disk.h"
#import "QX9_GCPlistInfo_MY7.h"

@interface QX9_GCDataUtils_MY7 ()

@end

@implementation QX9_GCDataUtils_MY7


+ (NSMutableDictionary *)baseParames:(GCEvent)event
                     targetId:(int64_t)targetId
{
    NSMutableDictionary *parames = [NSMutableDictionary dictionary];
    
    parames[@"uid"] = @(MWCache.user.userId);
    parames[@"event"] = event.event;
    parames[@"op"] = @(event.op);
    parames[@"ts"] = @([NSDate timeInterval]);
    if(targetId >0){
        parames[@"targetId"] = @(targetId);
    }
    
    if(event.source && event.source.length >0){
        parames[@"source"] = event.source;
    }
    //集合
   // parames[@"targetIdList"]
    parames[@"register"] = @(MWCache.user.registerTime);
    parames[@"gender"] = @(MWCache.user.gender);
    parames[@"appId"] =@(kAppId);
    return parames;
}



+ (void)reportEvent:(GCEvent)event targetId:(int64_t)targetId
{
   /* if(MWCache.isDebug){
        return;
    }*/
    
    NSDictionary *parames = [QX9_GCDataUtils_MY7 baseParames:event targetId:targetId];
    
    
    MWLog(@"report event:%@ \n op:%@ \n parames:%@",event.event,@(event.op),parames);
    
    [HttpUtil.sharedHttp appReportRequest:parames];
}

+ (void)reportEvent:(GCEvent)event
{
    [QX9_GCDataUtils_MY7 reportEvent:event targetId:0];
}




+ (void)reportEvent:(GCEvent)event rtcExt:(NSDictionary *)rtcExt targetId:(int64_t)targetId
{
    NSMutableDictionary *parames = [QX9_GCDataUtils_MY7 baseParames:event targetId:targetId];
    if(rtcExt){
        [parames addEntriesFromDictionary:rtcExt];
    }
    MWLog(@"report event:%@ \n op:%@ \n parames:%@",event.event,@(event.op),parames);
    [HttpUtil.sharedHttp appReportRequest:parames];
}




@end
