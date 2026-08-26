# frozen_string_literal: true

describe PaymentProcessor do
  let(:gateway) { double('PaymentProcessor gateway', charge: charge_result, refund: refund_result) }
  let(:logger) { spy('PaymentProcessor logger') }
  let(:processor) { described_class.new(gateway: gateway, logger: logger) }

  describe '#process' do
    context 'with valid arguments' do
      it 'charges the gateway and returns the result' do
        allow(gateway).to receive(:charge).with(100, 'account_1').and_return(charge_result)

        result = processor.process(100, 'account_1')

        expect(result).to eq(charge_result)
        expect(gateway).to have_received(:charge).with(100, 'account_1')
      end

      it 'logs the successful charge' do
        processor.process(100, 'account_1')

        expect(logger).to have_received(:info).with('Charged 100 to account_1')
      end
    end

    context 'when the gateway raises an error' do
      it 'logs the error and re-raises it' do
        allow(gateway).to receive(:charge).and_raise(StandardError, 'Gateway error')

        expect { processor.process(100, 'account_1') }.to raise_error(StandardError, 'Gateway error')
        expect(logger).to have_received(:error).with('Gateway error')
      end
    end

    context 'with invalid arguments' do
      it 'raises an ArgumentError when amount is not positive' do
        expect { processor.process(0, 'account_1') }.to raise_error(ArgumentError, 'Amount must be positive')
      end

      it 'raises an ArgumentError when account is nil' do
        expect { processor.process(100, nil) }.to raise_error(ArgumentError, 'Account required')
      end
    end
  end

  describe '#refund' do
    context 'with valid arguments' do
      it 'refunds through the gateway and returns the result' do
        allow(gateway).to receive(:refund).with(50, 'account_1').and_return(refund_result)

        result = processor.refund(50, 'account_1')

        expect(result).to eq(refund_result)
        expect(gateway).to have_received(:refund).with(50, 'account_1')
      end

      it 'logs successful refund' do
        processor.refund(50, 'account_1')

        expect(logger).to have_received(:info).with('Refunded 50 to account_1')
      end
    end

    context 'when the gateway raises an error' do
      it 'logs the error and re-raises it' do
        allow(gateway).to receive(:refund).and_raise(StandardError, 'Refund failed')

        expect { processor.refund(50, 'account_1') }.to raise_error(StandardError, 'Refund failed')
        expect(logger).to have_received(:error).with('Refund failed')
      end
    end

    context 'with invalid arguments' do
      it 'raises an ArgumentError when amount is not positive' do
        expect { processor.refund(0, 'account_1') }.to raise_error(ArgumentError, 'Amount must be positive')
      end

      it 'raises an ArgumentError when account is nil' do
        expect { processor.refund(100, nil) }.to raise_error(ArgumentError, 'Account required')
      end
    end
  end

  describe 'without a logger' do
    let(:processor) { described_class.new(gateway: gateway) }

    it 'processes payments without logging' do
      allow(gateway).to receive(:charge).and_return(charge_result)

      expect(processor.process(100, 'account_1')).to eq(charge_result)
      expect(gateway).to have_received(:charge).with(100, 'account_1')
    end
  end

  def charge_result
    { transaction_id: 'txn_123', status: 'success' }
  end

  def refund_result
    { transaction_id: 'ref_123', status: 'refunded' }
  end
end
