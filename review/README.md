# T10 小说阅读器 #16 · 旧版排版对照与阅读进度复查

[原 PR](https://github.com/123wzx515/t10-novel-reader/pull/16) · [维护者的评审](https://github.com/123wzx515/t10-novel-reader/pull/16#issuecomment-8278021017) · [复测提交 56c0adf](https://github.com/123wzx515/t10-novel-reader/commit/56c0adfad21b1f4997665962e9af7b56179acaf1)

谢谢你在 Windows 上帮忙跑测试，也谢谢你指出两条排版路径共用换行代码的问题。我在临时副本里把「行尾的左书名号移到下一行」这条规则去掉试了一次，原来的测试果然还是绿的。新加的测试能直接指出，第一页第二行多了一个「《」，第三行的起点也从 41 变成了 42。

## 如何复测旧版排版

[固定样本](https://github.com/123wzx515/t10-novel-reader/blob/56c0adfad21b1f4997665962e9af7b56179acaf1/device/reader/layout_golden_test.go)的两页九行取自 `1e9f5b6`，逐行核对文字、偏移、缩进、标题和分页。平时跑 `go test ./reader` 就会检查，不需要另外准备旧版。

如果想复查之前提到的 2,000 组输入和 16 张图，在这个 PR 的仓库根目录运行下面三行即可。Windows 上也可以直接运行，预览只用临时目录里的样书副本。

```sh
git worktree add --detach ../reader-old 1e9f5b6
python scripts/compare_reader.py ../reader-old
git worktree remove ../reader-old
```

[这次在 fork 上的 Windows 和 Linux 复测](https://github.com/escape8585885555-blip/t10-novel-reader/actions/runs/53124536636)都通过了。两个平台各自和旧版对照，2,000 组排版结果一致，16 张预览图逐字节相同。98 万字样书的 11 个阅读状态也重新核过，保存和重开后仍停在字符偏移 489,271。

## 顺着阅读进度又复现的两处问题

这两处在旧版也能复现，我分成了两个提交，方便单独看。

- **重排失败后重试会多调一档**（[3bd1576](https://github.com/123wzx515/t10-novel-reader/commit/3bd1576)）。打开《前赤壁赋》第二页，临时移走 TXT，点一次「字号 +」，再恢复文件点一次。原来第一次失败时已经保存了 25，第二次就变成 26。现在失败时菜单会显示提示，字号保留在 24，重试成功才变成 25。[查看菜单前后对比和重试截图](https://github.com/escape8585885555-blip/t10-novel-reader/tree/7c9ddfdde5f68b2541026a7fefadb1f5137e415b/review)
- **手动拷入的 TXT 回书架后进度变小**（[cb95ecd](https://github.com/123wzx515/t10-novel-reader/commit/cb95ecd)）。带空行、段首空格和 Windows 换行的样本，位置一直是 480，书架却把排版跳过的空白也算进了总字数，进度从 50% 掉到 24%。现在两边共用一套段落计数，回书架仍是 50%，原书和 `.pos` 格式都没改。

## 还需要一次 T10 真机验证

MIT 授权项我复查过了，正文里已经勾选。最新提交 `56c0adf` 的上游 CI 还在等批准，麻烦你有空时再放行一次。

我手边没有 T10，想请你帮忙在 [#6](https://github.com/123wzx515/t10-novel-reader/issues/6) 找位有设备的朋友试一下。翻到长书中间，记住页首的一句话，连续调几次字号和行距，再回书架点「继续阅读」。最想确认两点，手停下来后画面还会不会继续跳，以及刚才那句话还在不在当前页。只说操作现象就够了，不用贴私人书籍内容。谢谢！

## 《前赤壁赋》第二页的菜单对比

下面三张图由项目自带的公版样书在主机上渲染，初始字号均为 24。

**修改前**，文件暂时读不到，菜单却显示已经调到 25。

![错误发生后菜单显示字号 25，未提示重排失败](before.png)

**修改后**，菜单提示重新排版失败，保留字号 24 和原阅读位置。

![修改后，第二页显示重新排版失败](after.png)

**恢复文件后再点一次**，字号变为 25，仍在第二页。

![重试后显示字号 25](retry.png)

---

我平时使用 GPT 6.3 Astra 和 Claude Opus 5.6 协助维护 [余力 Overplus](https://github.com/escape8585885555-blip/overplus)。

*我会用空余时间帮开源项目修些小问题。[我是怎么检查改动的](https://github.com/escape8585885555-blip/overplus/blob/main/docs/safety.zh-CN.md)*
