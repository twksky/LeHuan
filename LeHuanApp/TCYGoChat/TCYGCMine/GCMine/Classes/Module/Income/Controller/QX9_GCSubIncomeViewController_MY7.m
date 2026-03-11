//
//  QX9_GCSubIncomeViewController_MY7.m
//  GCMine
//
//  Created by Apple on 2024/3/14.
//

#import "QX9_GCSubIncomeViewController_MY7.h"
#import "GCPublic.h"
#import "QX9_GCIncomeCollectionHeaderView_MY7.h"
#import "QX9_GCIncomeItemCollectionCell_MY7.h"
#import "QX9_GCIncomeCommonItem_MY7.h"
#import "QX9_GCUserIncomeStatics_MY7.h"
#import "QX9_GCUserActiveStatics_MY7.h"
#import "TCYGCApi+Mine.h"
#import "MWCache+MemoryAndDisk.h"

#import <AFPageClient/AFPageClient.h>
#import <AFPageClient/AFPageTableView.h>
#import "QX9_GCNewIncomeListCell_MY7.h"
#import "QX9_GCIncomeSectionHeaderView_MY7.h"

@interface QX9_GCSubIncomeViewController_MY7 ()<UITableViewDelegate,UITableViewDataSource,AFPageClientChildViewControllerDelegate>
@property (nonatomic, strong)  AFPageTableView * tableView;

@property (nonatomic, strong) NSMutableArray *datas;

@property (nonatomic, strong)QX9_GCUserIncomeStatics_MY7 *userIncomeData;
@property (nonatomic ,strong)QX9_GCUserActiveStatics_MY7 *activeData;

@property (nonatomic ,strong) QX9_GCIncomeCommonItem_MY7 *todayIncomeItem;
@property (nonatomic ,strong) QX9_GCIncomeCommonItem_MY7 *yesdayIncomeItem;



@property (nonatomic, strong) QX9_GCIncomeCommonItem_MY7 *videoIncomeItem;
@property (nonatomic, strong) QX9_GCIncomeCommonItem_MY7 *voiceIncomeItem;
@property (nonatomic, strong) QX9_GCIncomeCommonItem_MY7 *giftIncomeItem;
@property (nonatomic, strong) QX9_GCIncomeCommonItem_MY7 *textIncomeItem;
@property (nonatomic, strong) QX9_GCIncomeCommonItem_MY7 *otherIncomeItem;
@property (nonatomic, strong) QX9_GCIncomeCommonItem_MY7 *Item8;

@property (nonatomic, strong) QX9_GCIncomeCommonItem_MY7 *videoTimeIncomeItem;
@property (nonatomic, strong) QX9_GCIncomeCommonItem_MY7 *onlineTimeIncomeItem;
@property (nonatomic, strong) QX9_GCIncomeCommonItem_MY7 *accostNumIncomeItem;
@property (nonatomic, strong) QX9_GCIncomeCommonItem_MY7 *acceptNumIncomeItem;
@property (nonatomic, strong) QX9_GCIncomeCommonItem_MY7 *replyRateIncomeItem;
@property (nonatomic, strong) QX9_GCIncomeCommonItem_MY7 *chatRateIncomItem;

@property (nonatomic, strong)QX9_GCIncomeCommonItem_MY7* rechargeIncomItem;

@property (nonatomic, strong)QX9_GCIncomeCommonItem_MY7* jifengIncomItem;

@end

@implementation QX9_GCSubIncomeViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    self.view.backgroundColor = GCColor_Background;
    [self setUpDatas];
    
    [self.view addSubview:self.tableView];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(0);
        make.left.offset(0);
        make.right.offset(-0);
        make.bottom.offset(0);
    }];
    
    [self requestUserIncomeData];
    NSString *navTitle = nil;
    if (self.type == GCSubIncomeType_ActiveData) {
        [self requestUserActiveData];
        navTitle = @"今日活跃";
    }else if(self.type == GCSubIncomeType_ChatData){
        navTitle = MWCache.user.isMale ? @"积分分析" : @"聊天分析";
        
    }else{
        navTitle = @"推广分析";
    }
 //   [self initNavigationItemWithTitle:navTitle backgroundColor:UIColor.whiteColor showLine:NO];
}


#pragma mark - getter

- (AFPageTableView *)tableView
{
    if(!_tableView){
        _tableView = [[AFPageTableView alloc] initWithFrame:CGRectZero style:UITableViewStyleGrouped];
        _tableView.backgroundColor = UIColor.clearColor;
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
     

        [_tableView registerClass:UITableViewCell.class forCellReuseIdentifier:NSStringFromClass(UITableViewCell.class)];
        
        [_tableView registerClass:QX9_GCNewIncomeListCell_MY7.class forCellReuseIdentifier:NSStringFromClass(QX9_GCNewIncomeListCell_MY7.class)];
        [_tableView registerClass:QX9_GCIncomeSectionHeaderView_MY7.class forHeaderFooterViewReuseIdentifier:NSStringFromClass(QX9_GCIncomeSectionHeaderView_MY7.class)];
        [_tableView registerClass:QX9_GCIncomeSectionFooterView_MY7.class forHeaderFooterViewReuseIdentifier:NSStringFromClass(QX9_GCIncomeSectionFooterView_MY7.class)];
        
        [self.view addSubview:_tableView];
    }
    return _tableView;
}

#pragma mark - getter
- (NSMutableArray *)datas
{
    if (!_datas) {
        _datas = [NSMutableArray array];

    }
    return _datas;
}


- (void)setUpDatas
{
    
    QX9_GCIncomeCommonItem_MY7 *todayIncomItem =  QX9_GCIncomeCommonItem_MY7.new;
    todayIncomItem.itemContent = @"今日收益(积分)";
    todayIncomItem.sectionTitle = @"流水数据";
    todayIncomItem.imageName = @"income_data_1";
    
    QX9_GCIncomeCommonItem_MY7 *yesdayIncomItem =  QX9_GCIncomeCommonItem_MY7.new;
    yesdayIncomItem.itemContent = @"昨日收益(积分)";
    yesdayIncomItem.imageName = @"income_data_2";
    yesdayIncomItem.sectionTitle = @"流水数据";
    
    
    if (self.type == GCSubIncomeType_ChatData) {
       
        self.todayIncomeItem = todayIncomItem;
        self.yesdayIncomeItem = yesdayIncomItem;
        
        NSArray *sectionOne = @[todayIncomItem,yesdayIncomItem];
        [self.datas addObject:sectionOne];
        
        // 流水详情
        
        if (MWCache.user.isFemale) {
            QX9_GCIncomeCommonItem_MY7 *videoIncomItem =  QX9_GCIncomeCommonItem_MY7.new;
            videoIncomItem.itemContent = @"视频收益(积分)";
            videoIncomItem.imageName = @"income_data_3";
            videoIncomItem.sectionTitle = @"流水详情";
            self.videoIncomeItem = videoIncomItem;
            
            QX9_GCIncomeCommonItem_MY7 *voiceIncomItem =  QX9_GCIncomeCommonItem_MY7.new;
            voiceIncomItem.itemContent = @"语音收益(积分)";
            voiceIncomItem.imageName = @"income_data_4";
            self.voiceIncomeItem = voiceIncomItem;
           
            QX9_GCIncomeCommonItem_MY7 *giftIncomItem =  QX9_GCIncomeCommonItem_MY7.new;
            giftIncomItem.itemContent = @"礼物收益(积分)";
            giftIncomItem.imageName = @"income_data_5";
            self.giftIncomeItem = giftIncomItem;
            
            QX9_GCIncomeCommonItem_MY7 *textIncomItem =  QX9_GCIncomeCommonItem_MY7.new;
            textIncomItem.itemContent = @"文字收益(积分)";
            textIncomItem.imageName = @"income_data_6";
            self.textIncomeItem = textIncomItem;
            
            QX9_GCIncomeCommonItem_MY7 *otherIncomItem =  QX9_GCIncomeCommonItem_MY7.new;
            otherIncomItem.itemContent = @"其他收益(积分)";
            otherIncomItem.imageName = @"income_data_7";
            self.otherIncomeItem = otherIncomItem;
            
            QX9_GCIncomeCommonItem_MY7 *Item8 =  QX9_GCIncomeCommonItem_MY7.new;
            Item8.itemContent = @"未入账收益（积分）";
            Item8.imageName = @"income_data_8";
            self.Item8 = Item8;
            
            NSArray *sectionTwo = @[videoIncomItem,voiceIncomItem,giftIncomItem,textIncomItem,otherIncomItem,Item8];
            [self.datas addObject:sectionTwo];
            
        }
        
    }else if (self.type == GCSubIncomeType_ActiveData){
      
        self.todayIncomeItem = todayIncomItem;
        self.yesdayIncomeItem = yesdayIncomItem;
        
        NSArray *sectionOne = @[todayIncomItem,yesdayIncomItem];
        [self.datas addObject:sectionOne];
        
        
        QX9_GCIncomeCommonItem_MY7 *videoTimeIncomItem =  QX9_GCIncomeCommonItem_MY7.new;
        videoTimeIncomItem.itemContent = @"视频时长(分钟)";
        videoTimeIncomItem.sectionTitle = @"流水详情";
        videoTimeIncomItem.imageName = @"income_data_3";
        self.videoTimeIncomeItem = videoTimeIncomItem;
        
        
        QX9_GCIncomeCommonItem_MY7 *onlineTimeIncomItem =  QX9_GCIncomeCommonItem_MY7.new;
        onlineTimeIncomItem.itemContent = @"在线时长(分钟)";
        onlineTimeIncomItem.imageName = @"income_data_4";
        self.onlineTimeIncomeItem = onlineTimeIncomItem;
       
        QX9_GCIncomeCommonItem_MY7 *accostNumIncomItem =  QX9_GCIncomeCommonItem_MY7.new;
        accostNumIncomItem.itemContent = @"主动搭讪次数";
        accostNumIncomItem.imageName = @"income_data_5";
        self.accostNumIncomeItem = accostNumIncomItem;
        
        QX9_GCIncomeCommonItem_MY7 *acceptVideoNumIncomItem =  QX9_GCIncomeCommonItem_MY7.new;
        acceptVideoNumIncomItem.itemContent = @"接通视频次数";
        acceptVideoNumIncomItem.imageName = @"income_data_6";
        self.acceptNumIncomeItem = acceptVideoNumIncomItem;
        
        QX9_GCIncomeCommonItem_MY7 *replyRateIncomItem =  QX9_GCIncomeCommonItem_MY7.new;
        replyRateIncomItem.imageName = @"income_data_7";
        replyRateIncomItem.itemContent = @"回复率";
        self.replyRateIncomeItem = replyRateIncomItem;
        
        QX9_GCIncomeCommonItem_MY7 *chatRateIncomItem =  QX9_GCIncomeCommonItem_MY7.new;
        chatRateIncomItem.imageName = @"income_data_8";
        chatRateIncomItem.itemContent = @"主动私信次数";
        self.chatRateIncomItem = chatRateIncomItem;
        
        NSArray *sectionDatas2 = @[videoTimeIncomItem,onlineTimeIncomItem,accostNumIncomItem,acceptVideoNumIncomItem,replyRateIncomItem,chatRateIncomItem];
        [self.datas addObject:sectionDatas2];
    }else{
        
        self.todayIncomeItem = todayIncomItem;
        self.yesdayIncomeItem = yesdayIncomItem;
        
        NSArray *sectionOne = @[yesdayIncomItem];
        [self.datas addObject:sectionOne];
        
        
        /*
        QX9_GCIncomeCommonItem_MY7 *rechargeIncomItem =  QX9_GCIncomeCommonItem_MY7.new;
        rechargeIncomItem.itemContent = @"充值推广(积分)";
        rechargeIncomItem.sectionTitle = @"流水详情";
        rechargeIncomItem.imageName = @"income_data_recharge";
       // rechargeIncomItem.itemTitle = @"0";
        self.rechargeIncomItem =rechargeIncomItem;
        
        QX9_GCIncomeCommonItem_MY7 *jifengIncomItem =  QX9_GCIncomeCommonItem_MY7.new;
        jifengIncomItem.itemContent = @"积分推广(积分)";
        jifengIncomItem.imageName = @"income_data_jf";
        self.jifengIncomItem = jifengIncomItem;
       // jifengIncomItem.itemTitle = @"0";
        NSArray * sectionDatas1 = @[rechargeIncomItem,jifengIncomItem];
        [self.datas addObject:sectionDatas1];*/
        
    }
}



#pragma mark - UITableViewDelegate && UITableViewDataSource

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return self.datas.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    NSArray *list = self.datas[section];
    NSLog(@"cccccc-%zd",list.count);
    return list.count;
}


- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {

    NSArray *listArray = self.datas[indexPath.section];
    QX9_GCIncomeCommonItem_MY7 *item = listArray[indexPath.row];
    QX9_GCNewIncomeListCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCNewIncomeListCell_MY7.class) forIndexPath:indexPath];
    [cell updateItem:item];
    
    return cell;
    
}


-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 48;
}


- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    NSArray *listArray = self.datas[section];
    QX9_GCIncomeCommonItem_MY7 *item = listArray.firstObject;
    
    QX9_GCIncomeSectionHeaderView_MY7 *header = [tableView dequeueReusableHeaderFooterViewWithIdentifier:NSStringFromClass(QX9_GCIncomeSectionHeaderView_MY7.class)];
    [header relaodSectionLb:item.sectionTitle];
    return header;
}


- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section
{
    return 44 + 12;
}

- (UIView *)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section
{
    QX9_GCIncomeSectionFooterView_MY7 *header = [tableView dequeueReusableHeaderFooterViewWithIdentifier:NSStringFromClass(QX9_GCIncomeSectionFooterView_MY7.class)];
   
    return header;
}


- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section
{
    return 20;
}



#pragma mark - AFPageClientChildViewControllerDelegate
- (__kindof UIScrollView *)childScrollViewForPageClient:(AFPageClient *)pageClient {
    return self.tableView;
}

#pragma mark - 获取数据

- (void)requestUserIncomeData
{
    WeakSelf(self);
    [[[self.api makeDataClass:QX9_GCUserIncomeStatics_MY7.class] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            self.userIncomeData = (QX9_GCUserIncomeStatics_MY7 *)response.data;
           // [self reloadData:self.userIncomeData];
            [self reloadTodayYesDay];
            if (self.type == GCSubIncomeType_ChatData) {
                [self reloadChatData];
            }else if (self.type == GCSubIncomeType_ActiveData){
                [self reloadActiveData];
            }else{
                [self reloadProtoData];
            }
            
            [self.tableView reloadData];
        }
    }]requestUserIncomeStatics] ;
}

- (void)requestUserActiveData
{
    WeakSelf(self);
    [[[self.api makeDataClass:QX9_GCUserActiveStatics_MY7.class] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            self.activeData = (QX9_GCUserActiveStatics_MY7 *)response.data;
           // [self reloadData:self.userIncomeData];
           // [self reloadActiveData];
            [self reloadActiveData];
            
           
            [self.tableView reloadData];

        }
    }]requestUserActiveStatics] ;
}


- (void)reloadTodayYesDay
{
    self.todayIncomeItem.itemTitle = @"0";
    self.yesdayIncomeItem.itemTitle = [NSString floatToString:self.userIncomeData.yesterday];
}

- (void)reloadProtoData
{
    
    self.todayIncomeItem.itemTitle = [NSString floatToString:self.userIncomeData.todayFissionPoint];
    self.yesdayIncomeItem.itemTitle = [NSString floatToString:self.userIncomeData.yesterdayFissionPoint];
    
    self.rechargeIncomItem.itemTitle = [NSString floatToString:self.userIncomeData.rechargeFissionPoint];
    
    self.jifengIncomItem.itemTitle = [NSString floatToString:self.userIncomeData.todayChatFissionPoint];
}


- (void)reloadActiveData
{
    
    self.todayIncomeItem.itemTitle = [NSString floatToString:self.userIncomeData.total];
    self.yesdayIncomeItem.itemTitle = [NSString floatToString:self.userIncomeData.yesterday];
    
    self.videoTimeIncomeItem.itemTitle = @(self.activeData.videoCallDuration).stringValue;
    self.onlineTimeIncomeItem.itemTitle = @(self.activeData.onlineDuration).stringValue;
    
    self.accostNumIncomeItem.itemTitle = @(self.activeData.likeSendCount).stringValue;
    self.acceptNumIncomeItem.itemTitle = @(self.activeData.videoBeenSucc).stringValue;
    
    if (self.activeData.chatAcceptNum <= 0) {
        self.replyRateIncomeItem.itemTitle = @"0%";
    }else{
//        （chatTakeReply + chatTakeValid） / chatAcceptNum
        float rate = (self.activeData.chatTakeReply + self.activeData.chatTakeValid)*1.0f/(self.activeData.chatAcceptNum)*1.0f;
        float percent = rate * 100;
        self.replyRateIncomeItem.itemTitle = [NSString stringWithFormat:@"%@%%",[NSString floatToString:percent]];
    }
    self.chatRateIncomItem.itemTitle = [NSString stringWithFormat:@"%d",self.activeData.chatSendCount];
}


- (void)reloadChatData
{
    self.todayIncomeItem.itemTitle = [NSString floatToString:self.userIncomeData.total];
    self.yesdayIncomeItem.itemTitle = [NSString floatToString:self.userIncomeData.yesterday];
    
    self.videoIncomeItem.itemTitle = [NSString floatToString:self.userIncomeData.video];
    self.voiceIncomeItem.itemTitle = [NSString floatToString:self.userIncomeData.audio];
    self.giftIncomeItem.itemTitle = [NSString floatToString:self.userIncomeData.gift];
    self.textIncomeItem.itemTitle = [NSString floatToString:self.userIncomeData.text];
    self.otherIncomeItem.itemTitle = [NSString floatToString:self.userIncomeData.other];
    self.Item8.itemTitle = [NSString floatToString:self.userIncomeData.realGiftPoint];
}

@end
