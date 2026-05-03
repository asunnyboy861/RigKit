import UIKit
import PDFKit

final class PDFGenerator {

    func generateEstimatePDF(estimate: Estimate) -> URL? {
        let pageWidth: CGFloat = 612
        let pageHeight: CGFloat = 792
        let margin: CGFloat = 50
        let contentWidth = pageWidth - margin * 2

        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight))

        let data = renderer.pdfData { context in
            context.beginPage()

            var y: CGFloat = margin

            y = drawHeader(y: y, margin: margin, contentWidth: contentWidth, title: "ESTIMATE", number: estimate.number, date: estimate.createdAt)

            y += 10
            y = drawClientInfo(y: y, margin: margin, client: estimate.job?.client)

            y += 20
            y = drawLineItems(y: y, margin: margin, contentWidth: contentWidth, items: estimate.job?.lineItems ?? [])

            y += 10
            y = drawTotals(y: y, margin: margin, contentWidth: contentWidth, subtotal: estimate.subtotal, taxRate: estimate.taxRate, taxAmount: estimate.taxAmount, total: estimate.total)

            if !estimate.clientMessage.isEmpty {
                y += 20
                let attrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 10), .foregroundColor: UIColor.gray]
                estimate.clientMessage.draw(with: CGRect(x: margin, y: y, width: contentWidth, height: 60), options: .usesLineFragmentOrigin, attributes: attrs, context: nil)
            }
        }

        let tempDir = FileManager.default.temporaryDirectory
        let url = tempDir.appendingPathComponent("\(estimate.number).pdf")
        try? data.write(to: url)
        return url
    }

    func generateInvoicePDF(invoice: Invoice) -> URL? {
        let pageWidth: CGFloat = 612
        let pageHeight: CGFloat = 792
        let margin: CGFloat = 50
        let contentWidth = pageWidth - margin * 2

        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight))

        let data = renderer.pdfData { context in
            context.beginPage()

            var y: CGFloat = margin

            y = drawHeader(y: y, margin: margin, contentWidth: contentWidth, title: "INVOICE", number: invoice.number, date: invoice.createdAt)

            y += 5
            let dueAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 10), .foregroundColor: UIColor.gray]
            let dueString = "Due: \(invoice.dueDate.formatted(date: .abbreviated, time: .omitted))"
            dueString.draw(at: CGPoint(x: margin, y: y), withAttributes: dueAttrs)
            y += 15

            y = drawClientInfo(y: y, margin: margin, client: invoice.job?.client)

            y += 20
            y = drawLineItems(y: y, margin: margin, contentWidth: contentWidth, items: invoice.job?.lineItems ?? [])

            y += 10
            y = drawTotals(y: y, margin: margin, contentWidth: contentWidth, subtotal: invoice.subtotal, taxRate: invoice.taxRate, taxAmount: invoice.taxAmount, total: invoice.total)
        }

        let tempDir = FileManager.default.temporaryDirectory
        let url = tempDir.appendingPathComponent("\(invoice.number).pdf")
        try? data.write(to: url)
        return url
    }

    @discardableResult
    private func drawHeader(y: CGFloat, margin: CGFloat, contentWidth: CGFloat, title: String, number: String, date: Date) -> CGFloat {
        var y = y
        let titleAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.boldSystemFont(ofSize: 24), .foregroundColor: UIColor.systemBlue]
        title.draw(at: CGPoint(x: margin, y: y), withAttributes: titleAttrs)
        y += 30

        let numberAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.boldSystemFont(ofSize: 14), .foregroundColor: UIColor.black]
        number.draw(at: CGPoint(x: margin, y: y), withAttributes: numberAttrs)

        let dateAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 10), .foregroundColor: UIColor.gray]
        let dateString = date.formatted(date: .abbreviated, time: .omitted)
        dateString.draw(at: CGPoint(x: margin + contentWidth - 120, y: y + 2), withAttributes: dateAttrs)
        y += 25

        let separator = UIBezierPath()
        separator.move(to: CGPoint(x: margin, y: y))
        separator.addLine(to: CGPoint(x: margin + contentWidth, y: y))
        UIColor.systemBlue.setStroke()
        separator.lineWidth = 2
        separator.stroke()
        y += 10

        return y
    }

    @discardableResult
    private func drawClientInfo(y: CGFloat, margin: CGFloat, client: Client?) -> CGFloat {
        var y = y
        guard let client = client else { return y }

        let labelAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 9), .foregroundColor: UIColor.gray]
        let valueAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 12), .foregroundColor: UIColor.black]

        "Bill To:".draw(at: CGPoint(x: margin, y: y), withAttributes: labelAttrs)
        y += 14
        client.name.draw(at: CGPoint(x: margin, y: y), withAttributes: valueAttrs)
        y += 16

        if !client.address.isEmpty {
            let addr = "\(client.address), \(client.city), \(client.state) \(client.zip)"
            addr.draw(at: CGPoint(x: margin, y: y), withAttributes: [.font: UIFont.systemFont(ofSize: 10), .foregroundColor: UIColor.gray])
            y += 14
        }

        return y
    }

    @discardableResult
    private func drawLineItems(y: CGFloat, margin: CGFloat, contentWidth: CGFloat, items: [LineItem]) -> CGFloat {
        var y = y

        let headerAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.boldSystemFont(ofSize: 10), .foregroundColor: UIColor.gray]
        "Description".draw(at: CGPoint(x: margin, y: y), withAttributes: headerAttrs)
        "Qty".draw(at: CGPoint(x: margin + contentWidth * 0.55, y: y), withAttributes: headerAttrs)
        "Price".draw(at: CGPoint(x: margin + contentWidth * 0.7, y: y), withAttributes: headerAttrs)
        "Amount".draw(at: CGPoint(x: margin + contentWidth * 0.85, y: y), withAttributes: headerAttrs)
        y += 18

        let separator = UIBezierPath()
        separator.move(to: CGPoint(x: margin, y: y))
        separator.addLine(to: CGPoint(x: margin + contentWidth, y: y))
        UIColor.lightGray.setStroke()
        separator.lineWidth = 0.5
        separator.stroke()
        y += 8

        let itemAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 11), .foregroundColor: UIColor.black]
        let subAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 9), .foregroundColor: UIColor.gray]

        for item in items {
            item.desc.draw(at: CGPoint(x: margin, y: y), withAttributes: itemAttrs)
            y += 14
            item.itemType.rawValue.draw(at: CGPoint(x: margin, y: y), withAttributes: subAttrs)
            String(format: "%.0f", item.quantity).draw(at: CGPoint(x: margin + contentWidth * 0.55, y: y - 14), withAttributes: itemAttrs)
            String(format: "$%.2f", item.unitPrice).draw(at: CGPoint(x: margin + contentWidth * 0.7, y: y - 14), withAttributes: itemAttrs)
            String(format: "$%.2f", item.total).draw(at: CGPoint(x: margin + contentWidth * 0.85, y: y - 14), withAttributes: [.font: UIFont.boldSystemFont(ofSize: 11), .foregroundColor: UIColor.black])
            y += 12
        }

        return y
    }

    @discardableResult
    private func drawTotals(y: CGFloat, margin: CGFloat, contentWidth: CGFloat, subtotal: Double, taxRate: Double, taxAmount: Double, total: Double) -> CGFloat {
        var y = y

        let separator = UIBezierPath()
        separator.move(to: CGPoint(x: margin, y: y))
        separator.addLine(to: CGPoint(x: margin + contentWidth, y: y))
        UIColor.lightGray.setStroke()
        separator.lineWidth = 0.5
        separator.stroke()
        y += 10

        let labelAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 11), .foregroundColor: UIColor.gray]
        let valueAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 11), .foregroundColor: UIColor.black]

        "Subtotal".draw(at: CGPoint(x: margin + contentWidth * 0.55, y: y), withAttributes: labelAttrs)
        String(format: "$%.2f", subtotal).draw(at: CGPoint(x: margin + contentWidth * 0.85, y: y), withAttributes: valueAttrs)
        y += 18

        if taxRate > 0 {
            String(format: "Tax (%.1f%%)", taxRate).draw(at: CGPoint(x: margin + contentWidth * 0.55, y: y), withAttributes: labelAttrs)
            String(format: "$%.2f", taxAmount).draw(at: CGPoint(x: margin + contentWidth * 0.85, y: y), withAttributes: valueAttrs)
            y += 18
        }

        let totalSeparator = UIBezierPath()
        totalSeparator.move(to: CGPoint(x: margin + contentWidth * 0.55, y: y))
        totalSeparator.addLine(to: CGPoint(x: margin + contentWidth, y: y))
        UIColor.black.setStroke()
        totalSeparator.lineWidth = 1
        totalSeparator.stroke()
        y += 10

        let totalLabelAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.boldSystemFont(ofSize: 14), .foregroundColor: UIColor.black]
        let totalValueAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.boldSystemFont(ofSize: 14), .foregroundColor: UIColor.systemBlue]

        "Total".draw(at: CGPoint(x: margin + contentWidth * 0.55, y: y), withAttributes: totalLabelAttrs)
        String(format: "$%.2f", total).draw(at: CGPoint(x: margin + contentWidth * 0.85, y: y), withAttributes: totalValueAttrs)

        return y + 20
    }
}
