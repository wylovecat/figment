// 字体探针：只用来检测「机器上有没有覆盖这些汉字的字体」。
// tests/run.sh 会把它渲染两次（正常 / --ignore-system-fonts）；
// 两次结果不一致说明缺字，Typst 会把缺的字画成方框而**不报错**。
#set page(width: 9cm, height: 2cm, margin: 0.3cm)
#set text(size: 13pt)
// 探针字要覆盖示例图注里出现过的字，缺一个就说明回退链不全
层序徽标返回深度配色栈顶队首尾入省略子树英里
