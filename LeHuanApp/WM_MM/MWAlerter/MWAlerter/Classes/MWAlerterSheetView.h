//
//  MWAlerterSheetView.h
//  MWAlerter
//
//  Created by apple on 2022/1/21.
//
//  底部弹窗

#import "MWAlerterView.h"
#import "MWAlerter.h"
#import "MWAlerterStyle.h"
#import "MWAlerterProtocol.h"

@interface MWAlerterSheetView : MWAlerterView <UITableViewDelegate, UITableViewDataSource>
 
/** 代理 */
@property (nonatomic, weak) id <MWAlerterProtocol>  delegate;

/** tableView */
@property (nonatomic, strong) UITableView           *tableView;

/** 底部按钮 */
@property (nonatomic, strong) UIButton              *bottomBtn;

@end
