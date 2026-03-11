//
//  MWTransformViewController.m
//  MWLottieExtension
//
//  Created by Alfie on 04/07/2022.
//  Copyright (c) 2022 Alfie. All rights reserved.
//

#import "MWTransformViewController.h"
#import "MWLottieTableViewCell.h"
#import "MWLottieModel.h"

@interface MWTransformViewController () <UITableViewDelegate, UITableViewDataSource>

/** table */
@property (nonatomic, strong) UITableView          *tableView;

/** 数据源 */
@property (nonatomic, strong) NSMutableArray <MWLottieModel *> *data;

@end

@implementation MWTransformViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.whiteColor;
    self.data = NSMutableArray.array;
    // 数据
    CGFloat cell_H = 40;
    CGFloat bubble_W = 56;
    for (int i = 0; i < 100; i++) {
        MWLottieModel *model = MWLottieModel.new;
        model.animationFile = @"bubble";
        model.animationBackground = @"background";
        model.cell_H = cell_H;
        model.bubble_W = bubble_W;
        MWLottieLayout *layout = MWLottieLayout.new;
        model.lottieLayout = layout;
        // 设置缩放倍数，统一缩放三分一
        layout.scale = 1/3.0;
        // 设置json是否镜像展示
        static BOOL isMirror = YES;
        isMirror = !isMirror;
        layout.isMirror = isMirror;
        // 添加要自定义布局的layer
        [layout setLayoutItem:[MWLottieLayoutItem itemWithPosition:(MWLottieLayoutPositionLeftTop) offset:(CGPointZero)] forLayer:@"左上角"];
        [layout setLayoutItem:[MWLottieLayoutItem itemWithPosition:(MWLottieLayoutPositionLeftBottom) offset:(CGPointZero)] forLayer:@"左下角"];
        [layout setLayoutItem:[MWLottieLayoutItem itemWithPosition:(MWLottieLayoutPositionRightTop) offset:(CGPointZero)] forLayer:@"右上角"];
        [layout setLayoutItem:[MWLottieLayoutItem itemWithPosition:(MWLottieLayoutPositionRightBottom) offset:(CGPointZero)] forLayer:@"右下角"];
        [self.data addObject:model];
        cell_H += 40;
        bubble_W += 30;
        if (cell_H > 300) {
            cell_H = 100;
        }
        if (bubble_W > UIScreen.mainScreen.bounds.size.width - 100) {
            bubble_W = UIScreen.mainScreen.bounds.size.width - 100;
        }
    }
    
    // tableView
    self.tableView = [[UITableView alloc] initWithFrame:self.view.bounds style:(UITableViewStylePlain)];
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    [self.view addSubview:self.tableView];
    
}


#pragma mark - UITableViewDelegate
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.data.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    MWLottieTableViewCell *cell = [self.tableView dequeueReusableCellWithIdentifier:@"MWLottieTableViewCell"];
    if (!cell) {
        cell = [[MWLottieTableViewCell alloc] initWithStyle:(UITableViewCellStyleDefault) reuseIdentifier:@"MWLottieTableViewCell"];
    }
    [cell attachData:self.data[indexPath.row]];
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return self.data[indexPath.row].cell_H;
}



@end
