import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:open_filex/open_filex.dart';
import 'package:share_plus/share_plus.dart';
import '../../data/models/receipt.dart';
import '../../data/services/receipt_api_service.dart';

const _navy = Color(0xFF102B4E);
const _green = Color(0xFF07845A);
const _muted = Color(0xFF64758A);
const _canvas = Color(0xFFF2F5F2);

class ReceiptDetailsScreen extends StatefulWidget {
  final String receiptId;
  final Receipt? initialReceipt;
  const ReceiptDetailsScreen({
    super.key,
    required this.receiptId,
    this.initialReceipt,
  });
  @override
  State<ReceiptDetailsScreen> createState() => _ReceiptDetailsScreenState();
}

class _ReceiptDetailsScreenState extends State<ReceiptDetailsScreen> {
  final _service = ReceiptApiService();
  Receipt? _receipt;
  bool _loading = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _receipt = widget.initialReceipt;
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final value = await _service.getReceipt(widget.receiptId);
      if (mounted) setState(() => _receipt = value);
    } catch (_) {
      if (mounted && _receipt == null) {
        setState(() => _error = 'Receipt details are unavailable.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _download({bool share = false, bool open = false}) async {
    final receipt = _receipt;
    if (receipt == null || _busy) return;
    setState(() => _busy = true);
    try {
      final file = await _service.downloadReceipt(receipt);
      if (share) {
        await SharePlus.instance.share(
          ShareParams(
            files: [XFile(file.path, mimeType: 'application/pdf')],
            text: 'MtongaMart receipt ${receipt.receiptNumber}',
          ),
        );
      } else if (open) {
        await OpenFilex.open(file.path);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Receipt saved: ${file.path}')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not download the receipt. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _service.resendEmail(widget.receiptId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Email resend requested. Check your inbox shortly.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not request email resend: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final receipt = _receipt;
    return Scaffold(
      backgroundColor: _canvas,
      appBar: AppBar(
        backgroundColor: _canvas,
        foregroundColor: _navy,
        elevation: 0,
        centerTitle: true,
        title: const Text('Receipt', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'More receipt actions',
            onSelected: (value) {
              if (value == 'resend') _resend();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'resend', child: Text('Resend email')),
            ],
          ),
          IconButton(
            tooltip: 'Share receipt',
            onPressed: receipt == null || _busy ? null : () => _download(share: true),
            icon: const Icon(Icons.ios_share_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _loading && receipt == null
          ? const Center(child: CircularProgressIndicator(color: _green))
          : receipt == null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_error ?? 'Receipt unavailable'),
                  const SizedBox(height: 10),
                  OutlinedButton(onPressed: _load, child: const Text('Retry')),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    children: [
                      const SizedBox(height: 12),
                      Center(
                        child: Container(
                          width: 112,
                          height: 112,
                          decoration: const BoxDecoration(
                            color: Color(0xFFE8F2ED), shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: CircleAvatar(
                              radius: 39,
                              backgroundColor: _green,
                              child: Icon(Icons.check_rounded, color: Colors.white, size: 44),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Payment successful', textAlign: TextAlign.center,
                        style: TextStyle(color: _green, fontSize: 23, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Text.rich(
                        TextSpan(children: [
                          TextSpan(
                            text: '${receipt.currency} ',
                            style: const TextStyle(color: _muted, fontSize: 22, fontWeight: FontWeight.w700),
                          ),
                          TextSpan(
                            text: receipt.amountPaid.toStringAsFixed(2),
                            style: const TextStyle(color: _navy, fontSize: 46, fontWeight: FontWeight.w800, letterSpacing: -1.4),
                          ),
                        ]),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        receipt.issuedAt == null ? 'Payment confirmed' : _dateTime(receipt.issuedAt!),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: _muted, fontSize: 16),
                      ),
                      const SizedBox(height: 24),
                      _receiptCard(receipt),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Row(
                        children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _busy ? null : () => _download(),
                            icon: const Icon(Icons.download_rounded),
                            label: const Text('Download PDF'),
                            style: FilledButton.styleFrom(
                              backgroundColor: _navy, foregroundColor: Colors.white,
                              minimumSize: const Size(0, 54),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _busy ? null : () => _download(share: true),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: _navy, side: const BorderSide(color: _navy, width: 1.5),
                              minimumSize: const Size(0, 54),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            child: const Text('Share receipt'),
                          ),
                        ),
                      ],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Thank you for shopping with MtongaMart',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: _navy, fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Need help? 265889949534',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: _muted, fontSize: 12),
                      ),
                    ]),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _receiptCard(Receipt receipt) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      boxShadow: const [BoxShadow(color: Color(0x120D2946), blurRadius: 24, offset: Offset(0, 8))],
    ),
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Row(
            children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(color: _navy, borderRadius: BorderRadius.circular(14)),
                child: Stack(
                  children: [
                    const Center(child: Text('M', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800))),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(color: Color(0xFF29C99A), shape: BoxShape.circle),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text.rich(TextSpan(children: [
                    TextSpan(text: 'Mtonga', style: TextStyle(color: _navy, fontSize: 17, fontWeight: FontWeight.w800)),
                    TextSpan(text: 'Mart', style: TextStyle(color: _green, fontSize: 17, fontWeight: FontWeight.w800)),
                  ])),
                  Text('Shop Smart. Live Better.', style: TextStyle(color: _muted, fontStyle: FontStyle.italic)),
                ]),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                decoration: BoxDecoration(border: Border.all(color: _navy, width: 1.5), borderRadius: BorderRadius.circular(9)),
                child: const Text('RECEIPT', style: TextStyle(color: _navy, fontWeight: FontWeight.w700, fontSize: 11, letterSpacing: .8)),
              ),
            ],
          ),
        ),
        const Divider(height: 1, indent: 20, endIndent: 20, color: Color(0xFFE4EAE7)),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
          child: Column(children: [
            const Row(children: [
              Expanded(child: Text('ITEM', style: _columnStyle)),
              SizedBox(width: 52, child: Text('QTY', textAlign: TextAlign.center, style: _columnStyle)),
              SizedBox(width: 112, child: Text('AMOUNT', textAlign: TextAlign.end, style: _columnStyle)),
            ]),
            const SizedBox(height: 9),
            if (receipt.items.isEmpty)
              const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Text('Item details are not available.', style: TextStyle(color: _muted)))
            else
              ...receipt.items.map((item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(children: [
                  Expanded(child: Text(item.productName, style: const TextStyle(color: _navy, fontSize: 15, fontWeight: FontWeight.w500))),
                  SizedBox(width: 52, child: Text('${item.quantity}', textAlign: TextAlign.center, style: const TextStyle(color: _navy, fontSize: 15))),
                  SizedBox(width: 112, child: Text(_money(item.totalPrice, receipt.currency), textAlign: TextAlign.end, style: const TextStyle(color: _navy, fontSize: 15))),
                ]),
              )),
            const Divider(height: 22, color: Color(0xFFE4EAE7)),
            _summaryRow('Subtotal', _money(receipt.subtotal, receipt.currency)),
            const SizedBox(height: 8),
            _summaryRow('Delivery fee', _money(receipt.deliveryFee, receipt.currency)),
            const Divider(height: 26, thickness: 2, color: _navy),
            _summaryRow('Total paid', _money(receipt.amountPaid, receipt.currency), bold: true),
          ]),
        ),
        _ticketDivider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(children: [
            _summaryRow('Receipt no.', receipt.receiptNumber),
            const SizedBox(height: 9),
            _summaryRow('Order no.', receipt.orderId),
            const SizedBox(height: 9),
            _referenceRow(receipt.paymentReference),
            const SizedBox(height: 9),
            _summaryRow('Status', 'Paid in full', valueColor: _green),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(mainAxisSize: MainAxisSize.min, children: _barcodeBars(receipt.receiptNumber)),
              ),
            ),
            const SizedBox(height: 7),
            Text(receipt.receiptNumber.split('').join(' '), style: const TextStyle(color: _muted, letterSpacing: 2, fontSize: 12)),
          ]),
        ),
        SizedBox(
          height: 7,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(
                22,
                (_) => const CircleAvatar(radius: 6, backgroundColor: _canvas),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _referenceRow(String reference) => Row(
    children: [
      const Expanded(child: Text('Payment ref.', style: TextStyle(color: _muted, fontSize: 14))),
      Flexible(
        child: Text(
          reference.isEmpty ? '—' : reference,
          textAlign: TextAlign.end,
          style: const TextStyle(color: _navy, fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ),
      if (reference.isNotEmpty) ...[
        const SizedBox(width: 8),
        IconButton(
          tooltip: 'Copy payment reference',
          visualDensity: VisualDensity.compact,
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: reference));
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Payment reference copied')),
            );
          },
          icon: const Icon(Icons.copy_rounded, size: 18),
          style: IconButton.styleFrom(
            backgroundColor: const Color(0xFFE8F2ED),
            foregroundColor: _navy,
            minimumSize: const Size(38, 38),
          ),
        ),
      ],
    ],
  );

  Widget _ticketDivider() => SizedBox(
    height: 14,
    child: Stack(alignment: Alignment.center, children: [
      Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Row(children: List.generate(44, (i) => Expanded(child: Container(height: 2, color: i.isEven ? const Color(0xFFD9E4DD) : Colors.transparent))))),
      Align(alignment: Alignment.centerLeft, child: Transform.translate(offset: const Offset(-8, 0), child: const CircleAvatar(radius: 12, backgroundColor: _canvas))),
      Align(alignment: Alignment.centerRight, child: Transform.translate(offset: const Offset(8, 0), child: const CircleAvatar(radius: 12, backgroundColor: _canvas))),
    ]),
  );
}

const _columnStyle = TextStyle(color: _muted, fontWeight: FontWeight.w700, fontSize: 12, letterSpacing: .7);

Widget _summaryRow(String label, String value, {bool bold = false, Color? valueColor}) => Row(
  children: [
    Expanded(child: Text(label, style: TextStyle(color: bold ? _navy : _muted, fontSize: bold ? 16 : 14, fontWeight: bold ? FontWeight.w700 : FontWeight.w400))),
    const SizedBox(width: 8),
    Flexible(child: Text(value, textAlign: TextAlign.end, style: TextStyle(color: valueColor ?? _navy, fontSize: bold ? 19 : 14, fontWeight: bold ? FontWeight.w800 : FontWeight.w500))),
  ],
);

List<Widget> _barcodeBars(String value) {
  final bars = <Widget>[];
  for (final code in value.codeUnits) {
    for (var bit = 0; bit < 7; bit++) {
      final dark = ((code >> bit) & 1) == 1;
      bars.add(Container(width: dark ? 1.6 : 0.8, height: 46, color: dark ? _navy : Colors.transparent));
      bars.add(const SizedBox(width: 0.8));
    }
    bars.add(const SizedBox(width: 1.4));
  }
  return bars;
}

String _money(num value, String currency) => '$currency ${value.toStringAsFixed(2)}';
String _dateTime(DateTime value) =>
    '${value.day} ${_month(value.month)} ${value.year} · ${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
String _month(int month) => const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][month - 1];
