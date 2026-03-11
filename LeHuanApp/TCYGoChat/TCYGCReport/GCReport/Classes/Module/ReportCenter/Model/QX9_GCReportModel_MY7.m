//
//  GCReportModel.m
//  GCReport
//
//  Created by alfie on 2022/8/2.
//

#import "QX9_GCReportModel_MY7.h"
#import <GCPublic/GCPublic.h>
#import <AFBrowser/AFBrowserItem.h>

@interface QX9_GCReportModel_MY7 ()

/** 举报原因富文本描述 */
@property (nonatomic, strong) NSMutableAttributedString        *displayReportReason;

/** 浏览器数据源 */
@property (nonatomic, strong) NSMutableArray <AFBrowserItem *> *browserItems;

@end

@implementation QX9_GCReportListModel_MY7
+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        @"reportRecordItem" : [QX9_GCReportModel_MY7 class],
    };
}
@end

@implementation QX9_GCReportModel_MY7

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"showReddot" : @"isRead",
    };
}

- (NSMutableArray <AFBrowserItem *> *)browserItems {
    if (!_browserItems) {
        _browserItems = NSMutableArray.array;
        for (NSString *url in self.images) {
            [_browserItems addObject:[AFBrowserItem itemWithImage:url coverImage:nil width:0 height:0 size:0]];
        }
    }
    return _browserItems;
}

/// 状态描述
- (NSString *)displayStatus {
    return self.status == GCReportStatusDone ? @"已处理" : @"处理中";
}

/// 举报原因富文本描述
- (NSMutableAttributedString *)displayReportReason {
    if (!_displayReportReason) {
        _displayReportReason = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"#%@#  ", self.reportReason]];
        [_displayReportReason appendAttributedString:[[NSAttributedString alloc] initWithString:self.desc ?: @"" attributes:@{NSForegroundColorAttributeName : GCColor_Text1}]];
    }
    return _displayReportReason;
}

@end
